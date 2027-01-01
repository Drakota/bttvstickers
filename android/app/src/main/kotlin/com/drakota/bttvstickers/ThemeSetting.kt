package com.drakota.bttvstickers

import org.json.JSONObject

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

        fun from(settings: JSONObject): ThemeSetting = when (settings.optString("theme")) {
            LIGHT_VALUE -> LIGHT
            DARK_VALUE -> DARK
            else -> SYSTEM
        }
    }
}
