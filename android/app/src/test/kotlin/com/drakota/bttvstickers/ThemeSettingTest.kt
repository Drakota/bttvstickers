package com.drakota.bttvstickers

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class ThemeSettingTest {
    @get:Rule
    val folder = TemporaryFolder()

    private fun settingsFile() = File(folder.root, "settings.json")

    private fun read(contents: String): ThemeSetting {
        settingsFile().writeText(contents)
        return ThemeSetting.from(readSettings(settingsFile()))
    }

    @Test
    fun readsTheThemeSavedByTheApp() {
        // The shape Settings.toJson() writes, so a theme picked before this change is followed.
        assertEquals(ThemeSetting.DARK, read("""{"theme":"ThemeMode.dark"}"""))
        assertEquals(ThemeSetting.LIGHT, read("""{"theme":"ThemeMode.light"}"""))
        assertEquals(ThemeSetting.SYSTEM, read("""{"theme":"ThemeMode.system"}"""))
    }

    @Test
    fun followsTheSystemWithoutASavedTheme() {
        assertEquals(ThemeSetting.SYSTEM, ThemeSetting.from(readSettings(settingsFile())))
        // The app creates the file as {} before anything is saved.
        assertEquals(ThemeSetting.SYSTEM, read("{}"))
        assertEquals(ThemeSetting.SYSTEM, read(""))
    }

    @Test
    fun followsTheSystemForAnUnknownOrBrokenTheme() {
        assertEquals(ThemeSetting.SYSTEM, read("""{"theme":"ThemeMode.sepia"}"""))
        assertEquals(ThemeSetting.SYSTEM, read("""{"theme":1}"""))
        assertEquals(ThemeSetting.SYSTEM, read("""{"theme":"""))
    }

    @Test
    fun neverChangesTheSettings() {
        val saved = """{"theme":"ThemeMode.dark"}"""
        read(saved)

        assertEquals(saved, settingsFile().readText())
    }

    @Test
    fun picksDarkColors() {
        assertTrue(ThemeSetting.DARK.isDark(systemIsDark = false))
        assertFalse(ThemeSetting.LIGHT.isDark(systemIsDark = true))
        assertTrue(ThemeSetting.SYSTEM.isDark(systemIsDark = true))
        assertFalse(ThemeSetting.SYSTEM.isDark(systemIsDark = false))
    }
}
