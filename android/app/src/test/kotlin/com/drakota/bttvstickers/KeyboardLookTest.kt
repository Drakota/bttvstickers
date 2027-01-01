package com.drakota.bttvstickers

import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class KeyboardLookTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun read(settings: String?): KeyboardLook {
        val file = File(folder.root, "settings.json")
        if (settings != null) file.writeText(settings)
        return KeyboardLook.read(file, systemIsDark = false)
    }

    @Test
    fun readsTheSettingsSavedByTheApp() {
        assertEquals(
            KeyboardLook(isDark = true, pauseAnimations = true),
            read("""{"theme":"ThemeMode.dark","pauseAnimations":true}"""),
        )
        assertEquals(
            KeyboardLook(isDark = false, pauseAnimations = false),
            read("""{"theme":"ThemeMode.light","pauseAnimations":false}"""),
        )
    }

    @Test
    fun playsAnimationsUntilTheyArePaused() {
        // Saved by a version from before animations could be paused.
        assertEquals(KeyboardLook(isDark = true, pauseAnimations = false), read("""{"theme":"ThemeMode.dark"}"""))
    }

    @Test
    fun keepsTheDefaultsWithoutReadableSettings() {
        val defaults = KeyboardLook(isDark = false, pauseAnimations = false)
        for (settings in listOf(null, "", "{}", """{"pauseAnimations":""", """{"pauseAnimations":1}""")) {
            assertEquals(defaults, read(settings))
        }
    }
}
