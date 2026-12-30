import Foundation
import Combine

struct StationScanFailure: Identifiable, Hashable {
    let station: RadioStation
    let reason: String

    var id: String { station.id }
}

@MainActor
final class StationScanner: ObservableObject {
    @Published var isScanning: Bool = false
    @Published var scannedCount: Int = 0
    @Published var totalCount: Int = 0
    @Published var reachableCount: Int = 0
    @Published var failedResults: [StationScanFailure] = []
    @Published var completedNormally: Bool = false

    private var scanTask: Task<Void, Never>?

    private let probeSession: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 5.0
        config.timeoutIntervalForResource = 6.5
        config.waitsForConnectivity = false
        config.httpMaximumConnectionsPerHost = 4
        return URLSession(configuration: config)
    }()

    func startScan(stations: [RadioStation]) {
        stopScan()
        guard !stations.isEmpty else { return }

        isScanning = true
        scannedCount = 0
        totalCount = stations.count
        reachableCount = 0
        failedResults = []
        completedNormally = false

        let maxConcurrency = 12
        let session = probeSession

        scanTask = Task {
            var nextIndex = 0

            await withTaskGroup(of: (RadioStation, String?).self) { group in
                let initialBatch = min(maxConcurrency, stations.count)
                for _ in 0..<initialBatch {
                    let st = stations[nextIndex]
                    nextIndex += 1
                    group.addTask {
                        let errorReason = await Self.probeStation(st, session: session)
                        return (st, errorReason)
                    }
                }

                while let (station, errorReason) = await group.next() {
                    if Task.isCancelled {
                        group.cancelAll()
                        break
                    }

                    self.scannedCount += 1
                    if let reason = errorReason {
                        self.failedResults.append(StationScanFailure(station: station, reason: reason))
                    } else {
                        self.reachableCount += 1
                    }

                    if nextIndex < stations.count && !Task.isCancelled {
                        let st = stations[nextIndex]
                        nextIndex += 1
                        group.addTask {
                            let reason = await Self.probeStation(st, session: session)
                            return (st, reason)
                        }
                    }
                }
            }

            let cancelled = Task.isCancelled
            self.isScanning = false
            self.completedNormally = !cancelled
        }
    }

    func stopScan() {
        scanTask?.cancel()
        scanTask = nil
        isScanning = false
    }

    func clearFailures() {
        failedResults = []
    }

    /// Probes an online radio URL without downloading the infinite stream.
    /// Returns nil when reachable & valid, or a short Chinese failure reason.
    nonisolated private static func probeStation(_ station: RadioStation, session: URLSession) async -> String? {
        guard let url = station.streamURL else {
            return "地址格式无效"
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        request.setValue("AuraRadio/1.0", forHTTPHeaderField: "User-Agent")
        request.setValue("*/*", forHTTPHeaderField: "Accept")

        do {
            let (bytes, response) = try await session.bytes(for: request)
            guard let http = response as? HTTPURLResponse else {
                return "无有效响应"
            }
            guard (200...299).contains(http.statusCode) else {
                return "HTTP \(http.statusCode)"
            }

            let contentType = (http.value(forHTTPHeaderField: "Content-Type") ?? "").lowercased()
            let looksHtml = contentType.contains("text/html")
            if looksHtml {
                return "返回网页而非音频"
            }

            if station.isHLS || url.pathExtension.lowercased() == "m3u8" {
                var headerBytes: [UInt8] = []
                headerBytes.reserveCapacity(256)
                var iterator = bytes.makeAsyncIterator()
                while headerBytes.count < 256, let byte = try await iterator.next() {
                    headerBytes.append(byte)
                }
                let text = String(decoding: headerBytes, as: UTF8.self)
                if text.contains("#EXTM3U") || contentType.contains("mpegurl") || contentType.contains("audio") {
                    return nil
                }
                return "无效 HLS 播放列表"
            }

            // For direct MP3/AAC/Icecast streams, HTTP 200 with non-HTML content type is playable
            return nil
        } catch let urlErr as URLError {
            switch urlErr.code {
            case .timedOut: return "连接超时"
            case .cannotFindHost, .dnsLookupFailed: return "域名无法解析"
            case .cannotConnectToHost, .networkConnectionLost: return "无法连接服务器"
            case .secureConnectionFailed, .serverCertificateUntrusted: return "证书/SSL异常"
            case .cancelled: return "已取消"
            default: return "网络错误(\(urlErr.code.rawValue))"
            }
        } catch {
            return "连接失败"
        }
    }
}
