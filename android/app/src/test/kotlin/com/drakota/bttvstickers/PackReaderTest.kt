package com.drakota.bttvstickers

import org.json.JSONException
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File

class PackReaderTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val packJson = """{"emotes": [{"code": "Kappa"}, {"code": "PogChamp"}]}"""

    private fun packFile() = File(folder.root, "pack.json")

    @Test
    fun readsTheSavedEmotes() {
        packFile().writeText(packJson)

        val emotes = PackReader(packFile()).readIfChanged()!!

        assertEquals(2, emotes.length())
        assertEquals("Kappa", emotes.getJSONObject(0).getString("code"))
    }

    @Test
    fun readsAPackSavedByTheApp() {
        // The shape Pack.toJson() writes, so packs saved before this change keep working.
        packFile().writeText(
            """{"emotes":[{"id":"55028cd2135896936880fdd7","code":"FeelsGoodMan","imageType":"png",""" +
                """"imageUrl":"https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png"}]}"""
        )

        val emote = PackReader(packFile()).readIfChanged()!!.getJSONObject(0)

        assertEquals("FeelsGoodMan", emote.getString("code"))
        assertEquals("png", emote.getString("imageType"))
        assertEquals("https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png", emote.getString("imageUrl"))
    }

    @Test
    fun readsAPackSavedByTheCurrentApp() {
        // Byte for byte what the current app writes (see test/pack_file_test.dart), so saved packs keep showing.
        packFile().writeText(
            """{"emotes":[""" +
                """{"id":"5ada077451d4120ea3918426","code":"monkaS","imageType":"png",""" +
                """"imageUrl":"https://cdn.betterttv.net/emote/5ada077451d4120ea3918426/3x.png"},""" +
                """{"id":"566ca04265dbbdab32ec054a","code":"catJAM","imageType":"gif",""" +
                """"imageUrl":"https://cdn.betterttv.net/emote/566ca04265dbbdab32ec054a/3x.gif"}""" +
                """]}"""
        )

        val emotes = PackReader(packFile()).readIfChanged()!!

        assertEquals(2, emotes.length())
        assertEquals("monkaS", emotes.getJSONObject(0).getString("code"))
        assertEquals("gif", emotes.getJSONObject(1).getString("imageType"))
        assertEquals(
            "https://cdn.betterttv.net/emote/566ca04265dbbdab32ec054a/3x.gif",
            emotes.getJSONObject(1).getString("imageUrl"),
        )
    }

    @Test
    fun neverChangesThePack() {
        packFile().writeText(packJson)
        val reader = PackReader(packFile())
        reader.readIfChanged()
        reader.readIfChanged()

        assertEquals(packJson, packFile().readText())
    }

    @Test
    fun skipsAnUnchangedPack() {
        packFile().writeText(packJson)
        val reader = PackReader(packFile())
        reader.readIfChanged()

        assertNull(reader.readIfChanged())
    }

    @Test
    fun readsAgainOnceThePackChanges() {
        val file = packFile()
        file.writeText(packJson)
        file.setLastModified(1_000)
        val reader = PackReader(file)
        reader.readIfChanged()

        file.writeText("""{"emotes": [{"code": "LUL"}]}""")
        file.setLastModified(2_000)

        assertEquals(1, reader.readIfChanged()!!.length())
    }

    @Test
    fun isEmptyWithoutAPack() {
        assertEquals(0, PackReader(packFile()).readIfChanged()!!.length())
    }

    @Test
    fun isEmptyWithoutEmotes() {
        packFile().writeText("{}")

        assertEquals(0, PackReader(packFile()).readIfChanged()!!.length())
    }

    @Test
    fun retriesAfterABrokenPack() {
        val file = packFile()
        file.writeText("{\"emotes\": [")
        val reader = PackReader(file)

        try {
            reader.readIfChanged()
            throw AssertionError("Expected a JSONException")
        } catch (_: JSONException) {
        }
        file.writeText(packJson)

        assertEquals(2, reader.readIfChanged()!!.length())
    }
}
