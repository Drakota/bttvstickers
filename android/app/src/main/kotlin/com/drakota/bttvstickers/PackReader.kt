package com.drakota.bttvstickers

import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.IOException

/** Reads the emotes the app saved, only parsing pack.json again when it changed. */
class PackReader(private val packFile: File) {
    private var loadedModified: Long? = null

    /**
     * Returns null when pack.json hasn't changed since the last successful read.
     * Throws when the file can't be read or parsed, and tries again next time.
     * Blocks on disk, so call it off the main thread.
     */
    @Throws(IOException::class, JSONException::class)
    fun readIfChanged(): JSONArray? {
        val modified = if (packFile.exists()) packFile.lastModified() else NO_FILE
        if (modified == loadedModified) return null
        val emotes = if (modified == NO_FILE) {
            JSONArray()
        } else {
            JSONObject(packFile.readText(Charsets.UTF_8)).optJSONArray("emotes") ?: JSONArray()
        }
        loadedModified = modified
        return emotes
    }

    private companion object {
        const val NO_FILE = 0L
    }
}
