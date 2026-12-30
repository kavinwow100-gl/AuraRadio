import Foundation
import AVFoundation
import CoreMedia
import MediaPlayer
import UIKit
import Combine

enum PlaybackSource: Equatable {
    case none
    case radio(RadioStation)
    case local(LocalTrack)
}

enum PlaybackState: Equatable {
    case idle
    case loading
    case playing
    case paused
    case failed(String)

    var isActive: Bool {
        self == .playing || self == .loading
    }

    var statusLabel: String {
        switch self {
        case .idle: return "准备就绪"
        case .loading: return "正在连接电台..."
        case .playing: return "正在播放"
        case .paused: return "已暂停"
        case .failed(let msg): return msg
        }
    }
}

enum RadioAudioMode: String, CaseIterable, Identifiable {
    case music = "音乐高保真"
    case spoken = "播音人声清晰"

    var id: String { rawValue }

    var avMode: AVAudioSession.Mode {
        switch self {
        case .music: return .default
        case .spoken: return .spokenAudio
        }
    }
}

final class AudioPlayerManager: NSObject, ObservableObject {
    @Published private(set) var source: PlaybackSource = .none
    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var liveStreamTitle: String?

    // Local playback progress
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var localPlayMode: LocalPlayMode = .sequence

    // Audio mode for online radio
    @Published var radioAudioMode: RadioAudioMode = .music {
        didSet {
            configureAudioSession(activate: true)
            UserDefaults.standard.set(radioAudioMode.rawValue, forKey: "auraradio.audioMode")
        }
    }

    // Sleep timer
    @Published private(set) var sleepRemainingSeconds: Int = 0
    var isSleepTimerActive: Bool { sleepRemainingSeconds > 0 }

    let soundFX = SoundFXEngine()

    private var avPlayer: AVPlayer?
    private var itemStatusObserver: NSKeyValueObservation?
    private var timeControlObserver: NSKeyValueObservation?
    private var metadataOutput: AVPlayerItemMetadataOutput?
    private var stallObserver: NSObjectProtocol?
    private var failedToEndObserver: NSObjectProtocol?
    private var localEndObserver: NSObjectProtocol?
    private var localFallbackUsingAVPlayer: Bool = false

    private let lastStationKey = "auraradio.lastPlayedStationID.v1"
    private var hasRestoredLastStation = false

    private var stationQueue: [RadioStation] = []
    private var radioHistory: [RadioStation] = []
    private var localQueue: [LocalTrack] = []
    private var retryCount: Int = 0
    private var maxRetries: Int = 2

    private var progressTimer: Timer?
    private var sleepTimer: Timer?
    private var wasPlayingBeforeInterruption = false
    private var soundFXCancellable: AnyCancellable?

    private weak var repository: StationRepository?
    private weak var localMusicManager: LocalMusicManager?

    override init() {
        super.init()
        if let saved = UserDefaults.standard.string(forKey: "auraradio.audioMode"),
           let mode = RadioAudioMode(rawValue: saved) {
            self.radioAudioMode = mode
        }

        soundFX.onLocalTrackFinished = { [weak self] in
            self?.handleLocalTrackFinished()
        }

        soundFXCancellable = soundFX.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async {
                self?.objectWillChange.send()
            }
        }

        configureAudioSession(activate: false)
        setupRemoteCommands()
        observeSystemAudioNotifications()
    }

    deinit {
        progressTimer?.invalidate()
        sleepTimer?.invalidate()
        teardownRadioObservers()
        NotificationCenter.default.removeObserver(self)
    }

    func attach(repository: StationRepository, localMusicManager: LocalMusicManager) {
        self.repository = repository
        self.localMusicManager = localMusicManager

        if !hasRestoredLastStation && source == .none {
            hasRestoredLastStation = true
            if let savedID = UserDefaults.standard.string(forKey: lastStationKey),
               let lastStation = repository.station(byID: savedID) {
                stationQueue = repository.allStations
                source = .radio(lastStation)
                state = .paused
                updateNowPlayingInfo()
            }
        }
    }

    // MARK: - Derived Info

    var currentTitle: String {
        switch source {
        case .none: return "选择电台或本地音乐"
        case .radio(let station): return station.name
        case .local(let track): return track.title
        }
    }

    var currentSubtitle: String {
        switch source {
        case .none: return "全球 2800+ 电台 · 支持多格式本地音频"
        case .radio(let station):
            if let live = liveStreamTitle, !live.isEmpty {
                return "\(station.category) · \(live)"
            }
            return "\(station.category) · \(station.badgeText)"
        case .local(let track):
            return "\(track.artist) · \(track.formatBadge)"
        }
    }

    var isPlayingRadio: Bool {
        if case .radio = source { return true }
        return false
    }

    var isPlayingLocal: Bool {
        if case .local = source { return true }
        return false
    }

    var currentStation: RadioStation? {
        if case .radio(let st) = source { return st }
        return nil
    }

    var currentLocalTrack: LocalTrack? {
        if case .local(let tr) = source { return tr }
        return nil
    }

    var formattedSleepRemaining: String {
        guard sleepRemainingSeconds > 0 else { return "" }
        let m = sleepRemainingSeconds / 60
        let s = sleepRemainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    // MARK: - Radio Playback

    func playStation(_ station: RadioStation, in queue: [RadioStation]? = nil, recordHistory: Bool = true) {
        if recordHistory, case .radio(let previous) = source, previous.id != station.id {
            radioHistory.append(previous)
            if radioHistory.count > 30 {
                radioHistory.removeFirst()
            }
        }
        if let queue = queue, !queue.isEmpty {
            stationQueue = queue
        } else if stationQueue.isEmpty, let repo = repository {
            stationQueue = repo.allStations
        }

        stopLocalInternal()
        stopProgressTimer()
        teardownRadioObservers()
        avPlayer?.pause()

        source = .radio(station)
        state = .loading
        liveStreamTitle = nil
        currentTime = 0
        duration = 0
        retryCount = 0

        repository?.recordRecent(station)
        UserDefaults.standard.set(station.id, forKey: lastStationKey)
        configureAudioSession(activate: true)
        soundFX.setFadeVolume(1.0)
        soundFX.ensureEngineState()

        guard let url = station.streamURL else {
            state = .failed("电台地址无效")
            updateNowPlayingInfo()
            return
        }

        let asset = AVURLAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        item.preferredForwardBufferDuration = 5.0

        let metaOut = AVPlayerItemMetadataOutput(identifiers: nil)
        metaOut.setDelegate(self, queue: DispatchQueue.main)
        item.add(metaOut)
        metadataOutput = metaOut

        let player = AVPlayer(playerItem: item)
        player.automaticallyWaitsToMinimizeStalling = true
        player.allowsExternalPlayback = true
        player.preventsDisplaySleepDuringVideoPlayback = false
        player.volume = 1.0
        avPlayer = player

        observeRadioPlayer(player, item: item)
        player.play()
        updateNowPlayingInfo()
    }

    func reconnectCurrentStation() {
        guard case .radio(let station) = source else { return }
        playStation(station, in: stationQueue)
    }

    // MARK: - Local Playback

    func playLocalTrack(_ track: LocalTrack, in queue: [LocalTrack]? = nil) {
        if let queue = queue, !queue.isEmpty {
            localQueue = queue
        } else if let mgr = localMusicManager {
            localQueue = mgr.tracks
        }

        stopRadioInternal()
        localFallbackUsingAVPlayer = false
        source = .local(track)
        liveStreamTitle = nil
        configureAudioSession(activate: true)

        guard let fileURL = localMusicManager?.fileURL(for: track) else {
            state = .failed("未找到音频文件")
            return
        }

        do {
            let totalDuration = try soundFX.playLocalFile(at: fileURL)
            duration = totalDuration > 0 ? totalDuration : track.duration
            currentTime = 0
            state = .playing
            startProgressTimer()
            updateNowPlayingInfo()
        } catch {
            // Fallback to AVPlayer for containers AVAudioFile cannot open directly (e.g. MP4/M4B/3GP/AMR/M4R)
            soundFX.stopLocalPlayback(keepEngineIfAmbient: true)
            let item = AVPlayerItem(url: fileURL)
            let player = AVPlayer(playerItem: item)
            player.volume = 1.0
            avPlayer = player
            localFallbackUsingAVPlayer = true
            localEndObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak self] _ in
                self?.handleLocalTrackFinished()
            }
            duration = track.duration
            currentTime = 0
            state = .playing
            player.play()
            startProgressTimer()
            updateNowPlayingInfo()
        }
    }

    func seekLocal(to seconds: TimeInterval) {
        guard isPlayingLocal else { return }
        currentTime = max(0, min(duration, seconds))
        if localFallbackUsingAVPlayer {
            let cm = CMTime(seconds: currentTime, preferredTimescale: 600)
            avPlayer?.seek(to: cm)
        } else {
            soundFX.seekLocal(to: currentTime)
        }
        updateNowPlayingInfo()
    }

    func cycleLocalPlayMode() {
        localPlayMode = localPlayMode.next()
    }

    // MARK: - Unified Transport Controls

    func togglePlayPause() {
        switch source {
        case .none:
            if let first = repository?.favoriteStations.first ?? repository?.allStations.first {
                playStation(first)
            } else if let firstTrack = localMusicManager?.tracks.first {
                playLocalTrack(firstTrack)
            }
        case .radio(let station):
            if state == .playing || state == .loading {
                avPlayer?.pause()
                state = .paused
                updateNowPlayingInfo()
            } else if avPlayer == nil {
                playStation(station, in: stationQueue, recordHistory: false)
            } else if case .failed = state {
                playStation(station, in: stationQueue)
            } else {
                configureAudioSession(activate: true)
                avPlayer?.volume = 1.0
                soundFX.setFadeVolume(1.0)
                avPlayer?.play()
                state = .playing
                updateNowPlayingInfo()
            }
        case .local:
            if state == .playing {
                if localFallbackUsingAVPlayer {
                    avPlayer?.pause()
                } else {
                    soundFX.pauseLocal()
                }
                stopProgressTimer()
                state = .paused
                updateNowPlayingInfo()
            } else {
                configureAudioSession(activate: true)
                avPlayer?.volume = 1.0
                soundFX.setFadeVolume(1.0)
                if localFallbackUsingAVPlayer {
                    avPlayer?.play()
                } else {
                    soundFX.resumeLocal()
                }
                startProgressTimer()
                state = .playing
                updateNowPlayingInfo()
            }
        }
    }

    func pausePlayback() {
        switch source {
        case .none:
            break
        case .radio:
            avPlayer?.pause()
            state = .paused
            updateNowPlayingInfo()
        case .local:
            if localFallbackUsingAVPlayer {
                avPlayer?.pause()
            } else {
                soundFX.pauseLocal()
            }
            stopProgressTimer()
            state = .paused
            updateNowPlayingInfo()
        }
    }

    func playNext() {
        switch source {
        case .none:
            togglePlayPause()
        case .radio(let current):
            let list = stationQueue.isEmpty ? (repository?.allStations ?? []) : stationQueue
            guard !list.isEmpty else { return }
            if let idx = list.firstIndex(of: current) {
                let nextIdx = (idx + 1) % list.count
                playStation(list[nextIdx], in: list)
            } else {
                playStation(list[0], in: list)
            }
        case .local(let current):
            let list = localQueue.isEmpty ? (localMusicManager?.tracks ?? []) : localQueue
            guard !list.isEmpty else { return }
            if localPlayMode == .shuffle, list.count > 1 {
                let candidates = list.filter { $0.id != current.id }
                if let picked = candidates.randomElement() {
                    playLocalTrack(picked, in: list)
                    return
                }
            }
            if let idx = list.firstIndex(of: current) {
                let nextIdx = (idx + 1) % list.count
                playLocalTrack(list[nextIdx], in: list)
            } else {
                playLocalTrack(list[0], in: list)
            }
        }
    }

    func playPrevious() {
        switch source {
        case .none:
            togglePlayPause()
        case .radio(let current):
            let list = stationQueue.isEmpty ? (repository?.allStations ?? []) : stationQueue
            guard !list.isEmpty else { return }
            if let idx = list.firstIndex(of: current) {
                let prevIdx = (idx - 1 + list.count) % list.count
                playStation(list[prevIdx], in: list)
            } else {
                playStation(list[0], in: list)
            }
        case .local(let current):
            if currentTime > 4.0 {
                seekLocal(to: 0)
                return
            }
            let list = localQueue.isEmpty ? (localMusicManager?.tracks ?? []) : localQueue
            guard !list.isEmpty else { return }
            if let idx = list.firstIndex(of: current) {
                let prevIdx = (idx - 1 + list.count) % list.count
                playLocalTrack(list[prevIdx], in: list)
            } else {
                playLocalTrack(list[0], in: list)
            }
        }
    }

    func playRandomStation() {
        guard let all = repository?.allStations, !all.isEmpty else { return }
        let candidates = all.filter { $0.id != currentStation?.id }
        let picked = (candidates.isEmpty ? all : candidates).randomElement() ?? all[0]
        playStation(picked, in: all)
    }

    func playRandomNextFromLockScreen() {
        let pool = stationQueue.count > 1 ? stationQueue : (repository?.allStations ?? [])
        guard !pool.isEmpty else { return }
        let candidates = pool.filter { $0.id != currentStation?.id }
        let picked = (candidates.isEmpty ? pool : candidates).randomElement() ?? pool[0]
        playStation(picked, in: pool)
    }

    func playPreviousFromLockScreen() {
        if isPlayingRadio, let last = radioHistory.popLast() {
            playStation(last, in: stationQueue, recordHistory: false)
        } else {
            playPrevious()
        }
    }

    // MARK: - Sleep Timer (with 15s gentle fade-out)

    func setSleepTimer(minutes: Int) {
        sleepTimer?.invalidate()
        sleepTimer = nil

        guard minutes > 0 else {
            sleepRemainingSeconds = 0
            avPlayer?.volume = 1.0
            soundFX.setFadeVolume(1.0)
            return
        }

        sleepRemainingSeconds = minutes * 60
        avPlayer?.volume = 1.0
        soundFX.setFadeVolume(1.0)

        let timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.sleepRemainingSeconds > 1 {
                self.sleepRemainingSeconds -= 1
                if self.sleepRemainingSeconds <= 15 {
                    let ratio = Float(self.sleepRemainingSeconds) / 15.0
                    self.avPlayer?.volume = ratio
                    self.soundFX.setFadeVolume(ratio)
                }
            } else {
                self.sleepRemainingSeconds = 0
                self.sleepTimer?.invalidate()
                self.sleepTimer = nil
                self.pausePlayback()
                if self.soundFX.ambientMode != .off {
                    self.soundFX.ambientMode = .off
                }
                self.avPlayer?.volume = 1.0
                self.soundFX.setFadeVolume(1.0)
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        sleepTimer = timer
    }

    // MARK: - Internal Helpers

    private func handleLocalTrackFinished() {
        guard case .local(let track) = source else { return }
        if localPlayMode == .repeatOne {
            playLocalTrack(track, in: localQueue)
        } else {
            playNext()
        }
    }

    private func stopRadioInternal() {
        teardownRadioObservers()
        avPlayer?.pause()
        avPlayer = nil
    }

    private func stopLocalInternal() {
        if localFallbackUsingAVPlayer {
            avPlayer?.pause()
            avPlayer = nil
            localFallbackUsingAVPlayer = false
        }
        if let obs = localEndObserver {
            NotificationCenter.default.removeObserver(obs)
            localEndObserver = nil
        }
        soundFX.stopLocalPlayback(keepEngineIfAmbient: true)
    }

    private func startProgressTimer() {
        stopProgressTimer()
        let timer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
            guard let self = self, self.isPlayingLocal, self.state == .playing else { return }
            if self.localFallbackUsingAVPlayer, let p = self.avPlayer {
                let sec = CMTimeGetSeconds(p.currentTime())
                if sec.isFinite && sec >= 0 { self.currentTime = sec }
                if let itemDur = p.currentItem?.duration, itemDur.isValid && !itemDur.isIndefinite {
                    let durSec = CMTimeGetSeconds(itemDur)
                    if durSec.isFinite && durSec > 0 { self.duration = durSec }
                }
            } else {
                self.currentTime = self.soundFX.currentLocalTime
                if self.duration <= 0 {
                    self.duration = self.soundFX.currentLocalDuration
                }
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        progressTimer = timer
    }

    private func stopProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = nil
    }

    private func observeRadioPlayer(_ player: AVPlayer, item: AVPlayerItem) {
        itemStatusObserver = item.observe(\.status, options: [.new]) { [weak self] observedItem, _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch observedItem.status {
                case .readyToPlay:
                    self.retryCount = 0
                    if self.avPlayer?.timeControlStatus == .playing {
                        self.state = .playing
                    }
                    self.updateNowPlayingInfo()
                case .failed:
                    let msg = observedItem.error?.localizedDescription ?? "信号源暂时无法连接"
                    if self.retryCount < self.maxRetries {
                        self.retryCount += 1
                        self.state = .loading
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
                            guard let self = self, case .radio(let st) = self.source else { return }
                            self.retryCurrentRadioItem(station: st)
                        }
                    } else {
                        self.state = .failed("连接失败：\(msg)")
                        self.updateNowPlayingInfo()
                    }
                default:
                    break
                }
            }
        }

        timeControlObserver = player.observe(\.timeControlStatus, options: [.new]) { [weak self] observedPlayer, _ in
            DispatchQueue.main.async {
                guard let self = self, self.isPlayingRadio else { return }
                switch observedPlayer.timeControlStatus {
                case .waitingToPlayAtSpecifiedRate:
                    if case .failed = self.state { return }
                    self.state = .loading
                case .playing:
                    self.state = .playing
                case .paused:
                    if case .failed = self.state { return }
                    if self.state != .idle {
                        self.state = .paused
                    }
                @unknown default:
                    break
                }
                self.updateNowPlayingInfo()
            }
        }

        stallObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemPlaybackStalled,
            object: item,
            queue: .main
        ) { [weak self] _ in
            guard let self = self, case .radio(let st) = self.source else { return }
            self.state = .loading
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                guard let self = self, self.avPlayer?.timeControlStatus != .playing else { return }
                self.retryCurrentRadioItem(station: st)
            }
        }

        failedToEndObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemFailedToPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            guard let self = self else { return }
            self.state = .failed("播放中断，点此重连")
            self.updateNowPlayingInfo()
        }
    }

    private func retryCurrentRadioItem(station: RadioStation) {
        guard case .radio(let current) = source, current.id == station.id, let url = station.streamURL else { return }
        teardownRadioObservers()
        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 5.0
        let metaOut = AVPlayerItemMetadataOutput(identifiers: nil)
        metaOut.setDelegate(self, queue: DispatchQueue.main)
        item.add(metaOut)
        metadataOutput = metaOut

        let player = AVPlayer(playerItem: item)
        player.automaticallyWaitsToMinimizeStalling = true
        avPlayer = player
        observeRadioPlayer(player, item: item)
        player.play()
    }

    private func teardownRadioObservers() {
        itemStatusObserver?.invalidate()
        itemStatusObserver = nil
        timeControlObserver?.invalidate()
        timeControlObserver = nil
        metadataOutput = nil
        if let obs = stallObserver {
            NotificationCenter.default.removeObserver(obs)
            stallObserver = nil
        }
        if let obs = failedToEndObserver {
            NotificationCenter.default.removeObserver(obs)
            failedToEndObserver = nil
        }
    }

    // MARK: - AVAudioSession & Lock Screen

    private func configureAudioSession(activate: Bool) {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: radioAudioMode.avMode, options: [])
            if activate {
                try session.setActive(true)
            }
        } catch {
            // Best-effort session setup
        }
    }

    private func observeSystemAudioNotifications() {
        DispatchQueue.main.async {
            UIApplication.shared.beginReceivingRemoteControlEvents()
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioInterruption(_:)),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange(_:)),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
    }

    @objc private func handleAudioInterruption(_ notification: Notification) {
        guard let info = notification.userInfo,
              let typeRaw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeRaw) else { return }

        DispatchQueue.main.async {
            switch type {
            case .began:
                self.wasPlayingBeforeInterruption = (self.state == .playing)
                self.pausePlayback()
            case .ended:
                if let optRaw = info[AVAudioSessionInterruptionOptionKey] as? UInt {
                    let options = AVAudioSession.InterruptionOptions(rawValue: optRaw)
                    if options.contains(.shouldResume) && self.wasPlayingBeforeInterruption {
                        self.togglePlayPause()
                    }
                }
                self.wasPlayingBeforeInterruption = false
            @unknown default:
                break
            }
        }
    }

    @objc private func handleRouteChange(_ notification: Notification) {
        guard let info = notification.userInfo,
              let reasonRaw = info[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonRaw) else { return }

        if reason == .oldDeviceUnavailable {
            DispatchQueue.main.async {
                self.pausePlayback()
            }
        }
    }

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.isEnabled = true
        center.playCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            if self.state != .playing {
                self.togglePlayPause()
            }
            return .success
        }

        center.pauseCommand.isEnabled = true
        center.pauseCommand.addTarget { [weak self] _ in
            self?.pausePlayback()
            return .success
        }

        center.togglePlayPauseCommand.isEnabled = true
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.togglePlayPause()
            return .success
        }

        center.nextTrackCommand.isEnabled = true
        center.nextTrackCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            if self.isPlayingRadio {
                self.playRandomNextFromLockScreen()
            } else {
                self.playNext()
            }
            return .success
        }

        center.previousTrackCommand.isEnabled = true
        center.previousTrackCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            if self.isPlayingRadio {
                self.playPreviousFromLockScreen()
            } else {
                self.playPrevious()
            }
            return .success
        }

        center.changePlaybackPositionCommand.isEnabled = true
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self = self,
                  self.isPlayingLocal,
                  let posEvent = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            self.seekLocal(to: posEvent.positionTime)
            return .success
        }
    }

    private func updateNowPlayingInfo() {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: currentTitle,
            MPMediaItemPropertyArtist: currentSubtitle,
            MPNowPlayingInfoPropertyPlaybackRate: (state == .playing) ? 1.0 : 0.0
        ]

        switch source {
        case .radio:
            info[MPNowPlayingInfoPropertyIsLiveStream] = true
        case .local:
            info[MPNowPlayingInfoPropertyIsLiveStream] = false
            info[MPMediaItemPropertyPlaybackDuration] = duration
            info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentTime
        case .none:
            break
        }

        if let icon = UIImage(named: "AppIcon") ?? makeFallbackLockScreenArtwork() {
            let artwork = MPMediaItemArtwork(boundsSize: icon.size) { _ in icon }
            info[MPMediaItemPropertyArtwork] = artwork
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func makeFallbackLockScreenArtwork() -> UIImage? {
        let size = CGSize(width: 300, height: 300)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let colors = [
                UIColor(red: 0.09, green: 0.19, blue: 0.34, alpha: 1).cgColor,
                UIColor(red: 0.17, green: 0.51, blue: 0.52, alpha: 1).cgColor
            ]
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1]) {
                ctx.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 300, y: 300), options: [])
            }
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 42, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            let title = "风听电台" as NSString
            let rect = CGRect(x: 20, y: 120, width: 260, height: 60)
            let style = NSMutableParagraphStyle()
            style.alignment = .center
            var centered = attrs
            centered[.paragraphStyle] = style
            title.draw(in: rect, withAttributes: centered)
        }
    }
}

extension AudioPlayerManager: AVPlayerItemMetadataOutputPushDelegate {
    func metadataOutput(
        _ output: AVPlayerItemMetadataOutput,
        didOutputTimedMetadataGroups groups: [AVTimedMetadataGroup],
        from track: AVPlayerItemTrack?
    ) {
        for group in groups {
            for item in group.items {
                if let raw = item.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
                    liveStreamTitle = raw
                    updateNowPlayingInfo()
                    return
                }
            }
        }
    }
}
