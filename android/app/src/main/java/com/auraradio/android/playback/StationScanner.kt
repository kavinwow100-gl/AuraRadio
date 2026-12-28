package com.auraradio.android.playback

import com.auraradio.android.model.RadioStation
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Semaphore
import kotlinx.coroutines.sync.withPermit
import java.net.HttpURLConnection
import java.net.SocketTimeoutException
import java.net.URL
import java.net.UnknownHostException
import javax.net.ssl.SSLException

data class StationScanFailure(
    val station: RadioStation,
    val reason: String
)

data class StationScanState(
    val isScanning: Boolean = false,
    val scannedCount: Int = 0,
    val totalCount: Int = 0,
    val reachableCount: Int = 0,
    val failedResults: List<StationScanFailure> = emptyList(),
    val completedNormally: Boolean = false
)

class StationScanner(private val scope: CoroutineScope) {

    private val _state = MutableStateFlow(StationScanState())
    val state: StateFlow<StationScanState> = _state.asStateFlow()

    private var scanJob: Job? = null

    fun startScan(stations: List<RadioStation>) {
        stopScan()
        if (stations.isEmpty()) return

        _state.value = StationScanState(
            isScanning = true,
            scannedCount = 0,
            totalCount = stations.size,
            reachableCount = 0,
            failedResults = emptyList(),
            completedNormally = false
        )

        val semaphore = Semaphore(16)
        scanJob = scope.launch(Dispatchers.IO) {
            val jobs = stations.map { station ->
                async {
                    semaphore.withPermit {
                        if (!isActive) return@withPermit
                        val reason = probeStation(station)
                        if (!isActive) return@withPermit
                        _state.update { cur ->
                            if (reason == null) {
                                cur.copy(
                                    scannedCount = cur.scannedCount + 1,
                                    reachableCount = cur.reachableCount + 1
                                )
                            } else {
                                cur.copy(
                                    scannedCount = cur.scannedCount + 1,
                                    failedResults = cur.failedResults + StationScanFailure(station, reason)
                                )
                            }
                        }
                    }
                }
            }
            jobs.awaitAll()
            _state.update { cur ->
                cur.copy(isScanning = false, completedNormally = isActive)
            }
        }
    }

    fun stopScan() {
        scanJob?.cancel()
        scanJob = null
        _state.update { it.copy(isScanning = false) }
    }

    fun clearFailures() {
        _state.update { it.copy(failedResults = emptyList()) }
    }

    private fun probeStation(station: RadioStation): String? {
        var conn: HttpURLConnection? = null
        return try {
            var currentUrl = station.url.trim()
            var redirects = 0
            while (redirects < 5) {
                val url = URL(currentUrl)
                val connection = (url.openConnection() as? HttpURLConnection) ?: return "协议不支持"
                conn = connection
                connection.instanceFollowRedirects = false
                connection.requestMethod = "GET"
                connection.connectTimeout = 5000
                connection.readTimeout = 5000
                connection.setRequestProperty("User-Agent", "AuraRadio-Android/1.0")
                connection.setRequestProperty("Accept", "*/*")
                connection.connect()

                val code = connection.responseCode
                if (code in 300..399) {
                    val location = connection.getHeaderField("Location")
                    connection.disconnect()
                    if (location.isNullOrBlank()) return "重定向失效"
                    currentUrl = URL(url, location).toString()
                    redirects++
                    continue
                }

                if (code !in 200..299) {
                    return "HTTP $code"
                }

                val contentType = connection.contentType.orEmpty().lowercase()
                if (contentType.contains("text/html")) {
                    return "返回网页而非音频"
                }

                if (station.isHls || currentUrl.lowercase().contains(".m3u8")) {
                    val buf = ByteArray(256)
                    val read = connection.inputStream.use { it.read(buf) }
                    val head = if (read > 0) String(buf, 0, read, Charsets.UTF_8) else ""
                    if (head.contains("#EXTM3U") || contentType.contains("mpegurl") || contentType.contains("audio")) {
                        return null
                    }
                    return "无效 HLS 列表"
                }

                return null
            }
            "重定向过多"
        } catch (_: SocketTimeoutException) {
            "连接超时"
        } catch (_: UnknownHostException) {
            "域名无法解析"
        } catch (_: SSLException) {
            "SSL证书异常"
        } catch (_: Exception) {
            "无法连接服务器"
        } finally {
            try {
                conn?.disconnect()
            } catch (_: Exception) {
            }
        }
    }
}
