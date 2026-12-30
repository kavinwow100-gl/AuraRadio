package com.auraradio.android.data

import android.content.Context
import android.content.Intent
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.provider.OpenableColumns
import androidx.documentfile.provider.DocumentFile
import com.auraradio.android.model.LocalTrack
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.UUID

class LocalMusicRepository(private val context: Context) {

    private val prefs = context.getSharedPreferences("auraradio_local_music", Context.MODE_PRIVATE)
    private val internalDir: File
        get() = File(context.filesDir, "local_music").apply { if (!exists()) mkdirs() }

    private val supportedExtensions = setOf(
        "mp3", "flac", "m4a", "m4b", "m4r", "aac", "alac", "wav",
        "ogg", "oga", "opus", "amr", "3gp", "mp4", "webm", "mka",
        "mkv", "aiff", "aif", "aifc", "caf", "ac3", "eac3", "adts",
        "mid", "midi", "ape", "wma", "wv"
    )

    fun loadTracks(): List<LocalTrack> {
        val raw = prefs.getString(KEY_TRACKS, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            val list = mutableListOf<LocalTrack>()
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                val uriStr = obj.optString("uriString")
                val isInternal = obj.optBoolean("isInternalCopy", false)
                if (isInternal) {
                    val file = File(Uri.parse(uriStr).path ?: "")
                    if (!file.exists()) continue
                }
                list.add(
                    LocalTrack(
                        id = obj.getString("id"),
                        uriString = uriStr,
                        fileName = obj.optString("fileName"),
                        title = obj.optString("title"),
                        artist = obj.optString("artist", "本地离线音频"),
                        durationMs = obj.optLong("durationMs", 0L),
                        extension = obj.optString("extension", ""),
                        sizeBytes = obj.optLong("sizeBytes", 0L),
                        addedAt = obj.optLong("addedAt", System.currentTimeMillis()),
                        isInternalCopy = isInternal
                    )
                )
            }
            list.sortedByDescending { it.addedAt }
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun saveTracks(tracks: List<LocalTrack>) {
        val arr = JSONArray()
        tracks.forEach { t ->
            arr.put(
                JSONObject().apply {
                    put("id", t.id)
                    put("uriString", t.uriString)
                    put("fileName", t.fileName)
                    put("title", t.title)
                    put("artist", t.artist)
                    put("durationMs", t.durationMs)
                    put("extension", t.extension)
                    put("sizeBytes", t.sizeBytes)
                    put("addedAt", t.addedAt)
                    put("isInternalCopy", t.isInternalCopy)
                }
            )
        }
        prefs.edit().putString(KEY_TRACKS, arr.toString()).apply()
    }

    fun importDocumentUris(uris: List<Uri>, existing: List<LocalTrack>): Pair<List<LocalTrack>, Int> {
        val merged = existing.toMutableList()
        val existingKeys = existing.map { "${it.fileName}|${it.sizeBytes}" }.toMutableSet()
        var imported = 0

        for (uri in uris) {
            val track = ingestSingleUri(uri) ?: continue
            val key = "${track.fileName}|${track.sizeBytes}"
            if (existingKeys.add(key)) {
                merged.add(0, track)
                imported++
            }
        }
        saveTracks(merged)
        return merged to imported
    }

    fun importFolderTree(treeUri: Uri, existing: List<LocalTrack>): Pair<List<LocalTrack>, Int> {
        try {
            context.contentResolver.takePersistableUriPermission(
                treeUri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION
            )
        } catch (_: Exception) {
            // Some providers may not grant persistable tree permission
        }

        val rootDoc = DocumentFile.fromTreeUri(context, treeUri) ?: return existing to 0
        val audioDocs = mutableListOf<DocumentFile>()
        collectAudioFiles(rootDoc, audioDocs, depth = 0)

        val merged = existing.toMutableList()
        val existingKeys = existing.map { "${it.fileName}|${it.sizeBytes}" }.toMutableSet()
        var imported = 0

        for (doc in audioDocs) {
            val track = ingestSingleUri(doc.uri, knownName = doc.name, knownSize = doc.length()) ?: continue
            val key = "${track.fileName}|${track.sizeBytes}"
            if (existingKeys.add(key)) {
                merged.add(0, track)
                imported++
            }
        }
        saveTracks(merged)
        return merged to imported
    }

    fun removeTrack(track: LocalTrack, existing: List<LocalTrack>): List<LocalTrack> {
        if (track.isInternalCopy) {
            try {
                val path = Uri.parse(track.uriString).path
                if (!path.isNullOrBlank()) {
                    File(path).delete()
                }
            } catch (_: Exception) {
            }
        }
        val updated = existing.filterNot { it.id == track.id }
        saveTracks(updated)
        return updated
    }

    private fun collectAudioFiles(dir: DocumentFile, out: MutableList<DocumentFile>, depth: Int) {
        if (depth > 3 || out.size >= 500) return
        dir.listFiles().forEach { child ->
            if (child.isDirectory) {
                collectAudioFiles(child, out, depth + 1)
            } else if (child.isFile) {
                val name = child.name ?: return@forEach
                val ext = name.substringAfterLast('.', "").lowercase()
                if (ext in supportedExtensions) {
                    out.add(child)
                }
            }
        }
    }

    private fun ingestSingleUri(uri: Uri, knownName: String? = null, knownSize: Long = -1L): LocalTrack? {
        val (displayName, fileSize) = queryDisplayNameAndSize(uri, knownName, knownSize)
        val ext = displayName.substringAfterLast('.', "").lowercase()
        if (ext.isNotEmpty() && ext !in supportedExtensions) {
            val mime = context.contentResolver.getType(uri).orEmpty()
            if (!mime.startsWith("audio/")) return null
        }

        // Prefer zero-copy persistable URI permission; fallback to copying into private storage if provider rejects persistable grant.
        var finalUri = uri
        var isInternalCopy = false
        val persistableOk = try {
            context.contentResolver.takePersistableUriPermission(
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION
            )
            true
        } catch (_: Exception) {
            false
        }

        if (!persistableOk) {
            val copied = copyIntoInternalStorage(uri, displayName) ?: return null
            finalUri = Uri.fromFile(copied)
            isInternalCopy = true
        }

        val meta = extractMetadata(finalUri, displayName)
        return LocalTrack(
            id = UUID.randomUUID().toString(),
            uriString = finalUri.toString(),
            fileName = displayName,
            title = meta.title,
            artist = meta.artist,
            durationMs = meta.durationMs,
            extension = ext.ifBlank { "audio" },
            sizeBytes = maxOf(0L, fileSize),
            addedAt = System.currentTimeMillis(),
            isInternalCopy = isInternalCopy
        )
    }

    private fun copyIntoInternalStorage(uri: Uri, displayName: String): File? {
        return try {
            val safeName = displayName.replace(Regex("[^a-zA-Z0-9._\\-\\u4e00-\\u9fa5 ()]"), "_")
            val dest = File(internalDir, "${System.currentTimeMillis()}_$safeName")
            context.contentResolver.openInputStream(uri)?.use { input ->
                dest.outputStream().use { output ->
                    input.copyTo(output, bufferSize = 64 * 1024)
                }
            } ?: return null
            dest
        } catch (_: Exception) {
            null
        }
    }

    private fun queryDisplayNameAndSize(uri: Uri, knownName: String?, knownSize: Long): Pair<String, Long> {
        var name = knownName ?: uri.lastPathSegment?.substringAfterLast('/') ?: "audio_${System.currentTimeMillis()}.mp3"
        var size = knownSize
        try {
            context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null)
                ?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val nameIdx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        val sizeIdx = cursor.getColumnIndex(OpenableColumns.SIZE)
                        if (nameIdx >= 0) {
                            val queriedName = cursor.getString(nameIdx)
                            if (!queriedName.isNullOrBlank()) name = queriedName
                        }
                        if (sizeIdx >= 0 && !cursor.isNull(sizeIdx)) {
                            size = cursor.getLong(sizeIdx)
                        }
                    }
                }
        } catch (_: Exception) {
        }
        return name to size
    }

    private data class AudioMeta(val title: String, val artist: String, val durationMs: Long)

    private fun extractMetadata(uri: Uri, fallbackFileName: String): AudioMeta {
        val fallbackTitle = fallbackFileName.substringBeforeLast('.')
        var title = fallbackTitle
        var artist = "本地离线音频"
        var durationMs = 0L

        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(context, uri)
            val metaTitle = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_TITLE)?.trim()
            val metaArtist = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ARTIST)?.trim()
            val metaDur = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()
            if (!metaTitle.isNullOrBlank()) title = metaTitle
            if (!metaArtist.isNullOrBlank()) artist = metaArtist
            if (metaDur != null && metaDur > 0L) durationMs = metaDur
        } catch (_: Exception) {
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
        return AudioMeta(title, artist, durationMs)
    }

    companion object {
        private const val KEY_TRACKS = "local_tracks_v1"
    }
}
