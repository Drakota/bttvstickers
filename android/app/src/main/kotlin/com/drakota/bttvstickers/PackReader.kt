package com.drakota.bttvstickers

import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.IOException

/** Reads the packs the app saved, only parsing pack.json again when it changed. */
class PackReader(private val packFile: File) {
    private var loadedModified: Long? = null

    /**
     * Returns null when pack.json hasn't changed since the last successful read, or else at least one pack.
     * Throws when the file can't be read or parsed, and tries again next time.
     * Blocks on disk, so call it off the main thread.
     */
    @Throws(IOException::class, JSONException::class)
    fun readIfChanged(): List<Pack>? {
        val modified = if (packFile.exists()) packFile.lastModified() else NO_FILE
        if (modified == loadedModified) return null
        val packs = if (modified == NO_FILE) {
            listOf(Pack.first())
        } else {
            parse(packFile.readText(Charsets.UTF_8))
        }
        loadedModified = modified
        return packs
    }

    // The app describes the shape in pack_repository.dart. Up to 2.2.0 the file only held the emotes of one pack.
    private fun parse(json: String): List<Pack> {
        val saved = JSONObject(json)
        return saved.optJSONArray("packs").mapObjects(Pack::fromJson).ifEmpty {
            listOf(Pack.first(saved.optJSONArray("emotes").mapObjects(Emote::fromJson)))
        }
    }

    private companion object {
        const val NO_FILE = 0L
    }
}
