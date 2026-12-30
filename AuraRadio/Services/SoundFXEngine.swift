import Foundation
import Combine
import AVFoundation

enum EQPreset: String, CaseIterable, Identifiable, Codable {
    case flat = "原声"
    case hitfm = "HitFM 动感"
    case vocal = "人声清晰"
    case bassBoost = "重低音"
    case warmNight = "深夜暖声"
    case concertHall = "音乐厅"
    case custom = "自定义"

    var id: String { rawValue }

    /// Gains in dB for [60Hz, 230Hz, 910Hz, 3.6kHz, 8kHz, 14kHz]
    var bandGains: [Float] {
        switch self {
        case .flat:        return [0, 0, 0, 0, 0, 0]
        case .hitfm:       return [5.0, 2.5, -1.0, 3.0, 5.5, 4.0]
        case .vocal:       return [-2.0, 1.5, 4.5, 4.0, 1.0, -1.0]
        case .bassBoost:   return [7.5, 5.0, 1.0, -0.5, 0.5, 1.0]
        case .warmNight:   return [3.0, 2.5, 1.0, -1.5, -3.5, -4.5]
        case .concertHall: return [2.5, 1.5, 0.0, 2.0, 3.5, 4.0]
        case .custom:      return [0, 0, 0, 0, 0, 0]
        }
    }

    var defaultReverbMix: Float {
        switch self {
        case .concertHall: return 26
        case .warmNight:   return 10
        case .hitfm:       return 6
        default:           return 0
        }
    }

    static var selectablePresets: [EQPreset] {
        [.flat, .hitfm, .vocal, .bassBoost, .warmNight, .concertHall]
    }
}

enum AmbientSoundscape: String, CaseIterable, Identifiable, Codable {
    case off = "关闭"
    case breeze = "轻风草地"
    case rain = "细雨窗台"
    case fireplace = "暖炉微火"
    case vinyl = "复古黑胶"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .off: return "speaker.slash"
        case .breeze: return "wind"
        case .rain: return "cloud.drizzle"
        case .fireplace: return "flame"
        case .vinyl: return "opticaldisc"
        }
    }

    var shortHint: String {
        switch self {
        case .off: return "纯净收听"
        case .breeze: return "适合宫崎骏/纳格兰"
        case .rain: return "适合雨夜听台"
        case .fireplace: return "适合深夜暖声"
        case .vinyl: return "适合怀旧与 HitFM"
        }
    }
}

/// Lock-free DSP state read/written inside the AVAudioSourceNode audio render callback.
private final class AmbientSynthState {
    var modeRaw: Int32 = 0
    var volume: Float = 0.25
    var masterFade: Float = 1.0

    // Fast xorshift32 PRNG (no allocations on audio thread)
    private var rng: UInt32 = 0x1234_5678
    // Pink noise Paul Kellet filter state
    private var b0: Float = 0
    private var b1: Float = 0
    private var b2: Float = 0
    private var b3: Float = 0
    private var b4: Float = 0
    private var b5: Float = 0
    private var b6: Float = 0
    // Low-pass / high-pass filter memories
    private var lp1: Float = 0
    private var lp2: Float = 0
    private var lpR: Float = 0
    private var lfoPhase: Float = 0
    private var crackleEnv: Float = 0

    @inline(__always)
    private func nextWhite() -> Float {
        var x = rng
        x ^= x << 13
        x ^= x >> 17
        x ^= x << 5
        rng = x
        return (Float(Int32(bitPattern: x)) / Float(Int32.max))
    }

    @inline(__always)
    private func nextPink(_ white: Float) -> Float {
        b0 = 0.99886 * b0 + white * 0.0555179
        b1 = 0.99332 * b1 + white * 0.0750759
        b2 = 0.96900 * b2 + white * 0.1538520
        b3 = 0.86650 * b3 + white * 0.3104856
        b4 = 0.55000 * b4 + white * 0.5329522
        b5 = -0.7616 * b5 - white * 0.0168980
        let pink = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.11
        b6 = white * 0.115926
        return pink
    }

    func renderSample(sampleRate: Float) -> (Float, Float) {
        let mode = modeRaw
        guard mode != 0 else { return (0, 0) }

        let gain = volume * masterFade
        guard gain > 0.0001 else { return (0, 0) }

        let w = nextWhite()
        let p = nextPink(w)

        lfoPhase += 1.0 / max(1.0, sampleRate)
        if lfoPhase > 1000.0 { lfoPhase -= 1000.0 }

        switch mode {
        case 1:
            // Breeze: slow undulating warm wind over meadow
            let swell = 0.55 + 0.45 * sinf(lfoPhase * 0.42) * sinf(lfoPhase * 0.17 + 0.8)
            let cutoff: Float = 0.035 + 0.045 * swell
            lp1 += cutoff * (p - lp1)
            lp2 += (cutoff * 0.8) * (lp1 - lp2)
            let stereoOffset = 0.02 * sinf(lfoPhase * 0.31)
            lpR += (cutoff * (0.95 + stereoOffset)) * (p - lpR)
            let outL = lp2 * 1.45 * swell * gain
            let outR = lpR * 1.35 * swell * gain
            return (outL, outR)

        case 2:
            // Rain: soft steady window drizzle + tiny specular drops
            lp1 += 0.22 * (p - lp1)
            let hiss = (w - lp1) * 0.10
            var drop: Float = 0
            if (rng & 0x3FFF) == 1 {
                crackleEnv = 0.45
            }
            crackleEnv *= 0.992
            drop = crackleEnv * w * 0.28
            let base = (lp1 * 0.65 + hiss + drop) * gain
            let baseR = (lp1 * 0.62 - hiss * 0.8 + drop * 0.7) * gain
            return (base, baseR)

        case 3:
            // Fireplace: warm low hearth rumble + occasional soft wood crackles
            lp1 += 0.018 * (p - lp1)
            lp2 += 0.012 * (lp1 - lp2)
            if (rng & 0x7FFF) == 7 {
                crackleEnv = 0.85
            }
            crackleEnv *= 0.982
            let pop = crackleEnv * (w * 0.6)
            let out = (lp2 * 2.1 + pop * 0.35) * gain
            let outR = (lp2 * 2.0 + pop * 0.22) * gain
            return (out, outR)

        case 4:
            // Vintage Vinyl: gentle warm surface floor + soft micro-ticks
            lp1 += 0.14 * (p - lp1)
            if (rng & 0xFFFF) == 3 {
                crackleEnv = 0.55
            }
            crackleEnv *= 0.94
            let tick = crackleEnv * w * 0.22
            let out = (lp1 * 0.22 + tick) * gain
            return (out, out * 0.96)

        default:
            return (0, 0)
        }
    }
}

final class SoundFXEngine: ObservableObject {
    static let bandFrequencies: [Float] = [60, 230, 910, 3600, 8000, 14000]
    static let bandLabels: [String] = ["60Hz", "230Hz", "910Hz", "3.6k", "8k", "14k"]

    @Published var eqEnabled: Bool = true {
        didSet {
            eqNode.bypass = !eqEnabled
            persistSettings()
        }
    }

    @Published var selectedPreset: EQPreset = .flat {
        didSet { persistSettings() }
    }

    @Published var bandGains: [Float] = [0, 0, 0, 0, 0, 0] {
        didSet {
            applyBandGains()
            persistSettings()
        }
    }

    @Published var reverbMix: Float = 0 {
        didSet {
            reverbNode.wetDryMix = max(0, min(40, reverbMix))
            persistSettings()
        }
    }

    @Published var ambientMode: AmbientSoundscape = .off {
        didSet {
            updateAmbientSynthState()
            persistSettings()
            ensureEngineState()
        }
    }

    @Published var ambientVolume: Float = 0.28 {
        didSet {
            synthState.volume = max(0, min(1, ambientVolume))
            persistSettings()
        }
    }

    var onLocalTrackFinished: (() -> Void)?

    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let eqNode = AVAudioUnitEQ(numberOfBands: 6)
    private let reverbNode = AVAudioUnitReverb()
    private let synthState = AmbientSynthState()
    private var ambientSourceNode: AVAudioSourceNode?
    private let ambientFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!

    private var currentFile: AVAudioFile?
    private var connectedFormat: AVAudioFormat?
    private var totalFrames: AVAudioFramePosition = 0
    private var sampleRate: Double = 44100
    private var seekFrameOffset: AVAudioFramePosition = 0
    private var playbackToken = UUID()
    private var isLocalActive: Bool = false
    private var isLocalPaused: Bool = false
    private var fadeMultiplier: Float = 1.0

    private let eqStorageKey = "auraradio.soundfx.v1"

    init() {
        setupAudioGraph()
        loadPersistedSettings()
        applyBandGains()
        reverbNode.loadFactoryPreset(.mediumHall2)
        reverbNode.wetDryMix = reverbMix
        eqNode.bypass = !eqEnabled
        updateAmbientSynthState()
    }

    // MARK: - Setup

    private func setupAudioGraph() {
        engine.attach(playerNode)
        engine.attach(eqNode)
        engine.attach(reverbNode)

        for (index, freq) in Self.bandFrequencies.enumerated() {
            let band = eqNode.bands[index]
            band.filterType = .parametric
            band.frequency = freq
            band.bandwidth = 1.0
            band.gain = 0
            band.bypass = false
        }

        let state = synthState
        let sr = Float(ambientFormat.sampleRate)
        let sourceNode = AVAudioSourceNode(format: ambientFormat) { _, _, frameCount, audioBufferList -> OSStatus in
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            guard abl.count >= 2,
                  let left = abl[0].mData?.assumingMemoryBound(to: Float.self),
                  let right = abl[1].mData?.assumingMemoryBound(to: Float.self) else {
                return noErr
            }
            for frame in 0..<Int(frameCount) {
                let (l, r) = state.renderSample(sampleRate: sr)
                left[frame] = l
                right[frame] = r
            }
            return noErr
        }
        ambientSourceNode = sourceNode
        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: ambientFormat)

        // Default initial local branch connection
        connectLocalBranch(using: ambientFormat)
    }

    private func connectLocalBranch(using format: AVAudioFormat) {
        if let existing = connectedFormat,
           existing.sampleRate == format.sampleRate,
           existing.channelCount == format.channelCount {
            return
        }

        let wasRunning = engine.isRunning
        if wasRunning {
            engine.pause()
        }

        engine.disconnectNodeOutput(playerNode)
        engine.disconnectNodeOutput(eqNode)
        engine.disconnectNodeOutput(reverbNode)

        engine.connect(playerNode, to: eqNode, format: format)
        engine.connect(eqNode, to: reverbNode, format: format)
        engine.connect(reverbNode, to: engine.mainMixerNode, format: format)
        connectedFormat = format

        if wasRunning {
            try? engine.start()
        }
    }

    // MARK: - EQ & Ambient Controls

    func applyPreset(_ preset: EQPreset) {
        selectedPreset = preset
        if preset != .custom {
            bandGains = preset.bandGains
            reverbMix = preset.defaultReverbMix
        }
        if !eqEnabled {
            eqEnabled = true
        }
    }

    func setBandGain(index: Int, gain: Float) {
        guard bandGains.indices.contains(index) else { return }
        bandGains[index] = max(-12, min(12, gain))
        selectedPreset = .custom
    }

    func resetEQ() {
        applyPreset(.flat)
        reverbMix = 0
    }

    func setFadeVolume(_ multiplier: Float) {
        let clamped = max(0, min(1, multiplier))
        fadeMultiplier = clamped
        playerNode.volume = clamped
        synthState.masterFade = clamped
    }

    private func applyBandGains() {
        for index in 0..<min(eqNode.bands.count, bandGains.count) {
            eqNode.bands[index].gain = bandGains[index]
        }
    }

    private func updateAmbientSynthState() {
        switch ambientMode {
        case .off:       synthState.modeRaw = 0
        case .breeze:    synthState.modeRaw = 1
        case .rain:      synthState.modeRaw = 2
        case .fireplace: synthState.modeRaw = 3
        case .vinyl:     synthState.modeRaw = 4
        }
        synthState.volume = ambientVolume
    }

    func ensureEngineState() {
        let needsEngine = isLocalActive || ambientMode != .off
        if needsEngine {
            if !engine.isRunning {
                engine.prepare()
                try? engine.start()
            }
        } else {
            if engine.isRunning {
                engine.stop()
            }
        }
    }

    // MARK: - Local File Playback

    var currentLocalTime: TimeInterval {
        guard isLocalActive, sampleRate > 0 else { return 0 }
        if isLocalPaused {
            return Double(seekFrameOffset) / sampleRate
        }
        guard let nodeTime = playerNode.lastRenderTime,
              nodeTime.isSampleTimeValid,
              let playerTime = playerNode.playerTime(forNodeTime: nodeTime) else {
            return Double(seekFrameOffset) / sampleRate
        }
        let currentFrame = seekFrameOffset + playerTime.sampleTime
        let clamped = max(0, min(totalFrames, currentFrame))
        return Double(clamped) / sampleRate
    }

    var currentLocalDuration: TimeInterval {
        guard sampleRate > 0 else { return 0 }
        return Double(totalFrames) / sampleRate
    }

    func playLocalFile(at url: URL) throws -> TimeInterval {
        stopLocalPlayback(keepEngineIfAmbient: true)

        let file = try AVAudioFile(forReading: url)
        currentFile = file
        totalFrames = file.length
        sampleRate = file.processingFormat.sampleRate
        seekFrameOffset = 0
        isLocalActive = true
        isLocalPaused = false

        connectLocalBranch(using: file.processingFormat)
        setFadeVolume(1.0)
        ensureEngineState()
        scheduleFromCurrentOffset()
        playerNode.play()

        return currentLocalDuration
    }

    func pauseLocal() {
        guard isLocalActive, !isLocalPaused else { return }
        let currentPos = currentLocalTime
        seekFrameOffset = AVAudioFramePosition(currentPos * sampleRate)
        playbackToken = UUID()
        playerNode.pause()
        isLocalPaused = true
    }

    func resumeLocal() {
        guard isLocalActive, isLocalPaused else { return }
        ensureEngineState()
        if currentFile != nil {
            playbackToken = UUID()
            playerNode.stop()
            scheduleFromCurrentOffset()
        }
        playerNode.play()
        isLocalPaused = false
    }

    func seekLocal(to seconds: TimeInterval) {
        guard isLocalActive, let _ = currentFile, sampleRate > 0 else { return }
        let clampedSeconds = max(0, min(currentLocalDuration, seconds))
        seekFrameOffset = AVAudioFramePosition(clampedSeconds * sampleRate)
        playbackToken = UUID()
        playerNode.stop()

        if seekFrameOffset >= totalFrames {
            seekFrameOffset = max(0, totalFrames - 1)
        }

        if !isLocalPaused {
            ensureEngineState()
            scheduleFromCurrentOffset()
            playerNode.play()
        }
    }

    func stopLocalPlayback(keepEngineIfAmbient: Bool = true) {
        playbackToken = UUID()
        playerNode.stop()
        currentFile = nil
        totalFrames = 0
        seekFrameOffset = 0
        isLocalActive = false
        isLocalPaused = false
        if keepEngineIfAmbient {
            ensureEngineState()
        } else if engine.isRunning {
            engine.stop()
        }
    }

    private func scheduleFromCurrentOffset() {
        guard let file = currentFile else { return }
        let remaining = totalFrames - seekFrameOffset
        guard remaining > 0 else {
            DispatchQueue.main.async { [weak self] in
                self?.onLocalTrackFinished?()
            }
            return
        }

        let token = UUID()
        playbackToken = token
        let frameCount = AVAudioFrameCount(min(remaining, AVAudioFramePosition(UInt32.max)))

        playerNode.scheduleSegment(
            file,
            startingFrame: seekFrameOffset,
            frameCount: frameCount,
            at: nil,
            completionCallbackType: .dataPlayedBack
        ) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self,
                      self.playbackToken == token,
                      self.isLocalActive,
                      !self.isLocalPaused else { return }
                self.onLocalTrackFinished?()
            }
        }
    }

    // MARK: - Persistence

    private struct PersistedFX: Codable {
        let eqEnabled: Bool
        let preset: EQPreset
        let bandGains: [Float]
        let reverbMix: Float
        let ambientMode: AmbientSoundscape
        let ambientVolume: Float
    }

    private func persistSettings() {
        let dto = PersistedFX(
            eqEnabled: eqEnabled,
            preset: selectedPreset,
            bandGains: bandGains,
            reverbMix: reverbMix,
            ambientMode: ambientMode,
            ambientVolume: ambientVolume
        )
        if let data = try? JSONEncoder().encode(dto) {
            UserDefaults.standard.set(data, forKey: eqStorageKey)
        }
    }

    private func loadPersistedSettings() {
        guard let data = UserDefaults.standard.data(forKey: eqStorageKey),
              let dto = try? JSONDecoder().decode(PersistedFX.self, from: data) else { return }
        eqEnabled = dto.eqEnabled
        selectedPreset = dto.preset
        if dto.bandGains.count == 6 {
            bandGains = dto.bandGains
        }
        reverbMix = dto.reverbMix
        ambientMode = dto.ambientMode
        ambientVolume = dto.ambientVolume
    }
}
