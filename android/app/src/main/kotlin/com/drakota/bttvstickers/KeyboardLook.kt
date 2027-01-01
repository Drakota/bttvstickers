package com.drakota.bttvstickers

import java.io.File

/** What the keyboard's view is built from, so it's rebuilt when one of these changes. */
data class KeyboardLook(val isDark: Boolean, val pauseAnimations: Boolean) {
    companion object {
        fun read(settingsFile: File, systemIsDark: Boolean): KeyboardLook {
            val settings = readSettings(settingsFile)
            return KeyboardLook(
                isDark = ThemeSetting.from(settings).isDark(systemIsDark),
                pauseAnimations = settings.optBoolean("pauseAnimations"),
            )
        }
    }
}
