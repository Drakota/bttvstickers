package com.drakota.bttvstickers

import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.IOException

/** The settings the app saved, or an empty object when they can't be read. */
fun readSettings(settingsFile: File): JSONObject = try {
    JSONObject(settingsFile.readText(Charsets.UTF_8))
} catch (_: IOException) {
    JSONObject()
} catch (_: JSONException) {
    JSONObject()
}
