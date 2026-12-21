package com.drakota.bttvstickers

import org.json.JSONException
import org.json.JSONObject
import java.io.File
import java.io.IOException

enum class ThemeSetting {
    SYSTEM, LIGHT, DARK;

    fun isDark(systemIsDark: Boolean): Boolean = when (this) {
        SYSTEM -> systemIsDark
        LIGHT -> false
        DARK -> true
    }

    companion object {
        // The app saves Flutter's ThemeMode.toString()
        private const val LIGHT_VALUE = "ThemeMode.light"
        private const val DARK_VALUE = "ThemeMode.dark"

        @Throws(JSONException::class)
        fun parse(json: String): ThemeSetting = when (JSONObject(json).optString("theme")) {
            LIGHT_VALUE -> LIGHT
            DARK_VALUE -> DARK
            else -> SYSTEM
        }

        fun read(settingsFile: File): ThemeSetting = try {
            parse(settingsFile.readText(Charsets.UTF_8))
        } catch (_: IOException) {
            SYSTEM
        } catch (_: JSONException) {
            SYSTEM
        }
    }
}
