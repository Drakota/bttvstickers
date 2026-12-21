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

    private val packJson = """{"emotes": [${emoteJson("Kappa")}, ${emoteJson("PogChamp")}]}"""

    private fun emoteJson(code: String) =
        """{"id": "1", "code": "$code", "imageType": "png", "imageUrl": "https://example.com/1.png"}"""

    private fun packFile() = File(folder.root, "pack.json")

    @Test
    fun readsTheSavedEmotes() {
        packFile().writeText(packJson)

        val emotes = PackReader(packFile()).readIfChanged()!!

        assertEquals(2, emotes.size)
        assertEquals("Kappa", emotes[0].code)
    }

    @Test
    fun readsAPackSavedByTheApp() {
        // The shape Pack.toJson() writes, so packs saved before this change keep working.
        packFile().writeText(
            """{"emotes":[{"id":"55028cd2135896936880fdd7","code":"FeelsGoodMan","imageType":"png",""" +
                """"imageUrl":"https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png"}]}"""
        )

        val emote = PackReader(packFile()).readIfChanged()!!.first()

        assertEquals("FeelsGoodMan", emote.code)
        assertEquals("png", emote.imageType)
        assertEquals("https://cdn.betterttv.net/emote/55028cd2135896936880fdd7/3x.png", emote.imageUrl)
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

        assertEquals(2, emotes.size)
        assertEquals("monkaS", emotes[0].code)
        assertEquals("gif", emotes[1].imageType)
        assertEquals(
            "https://cdn.betterttv.net/emote/566ca04265dbbdab32ec054a/3x.gif",
            emotes[1].imageUrl,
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

        file.writeText("""{"emotes": [${emoteJson("LUL")}]}""")
        file.setLastModified(2_000)

        assertEquals(1, reader.readIfChanged()!!.size)
    }

    @Test
    fun isEmptyWithoutAPack() {
        assertEquals(0, PackReader(packFile()).readIfChanged()!!.size)
    }

    @Test
    fun isEmptyWithoutEmotes() {
        packFile().writeText("{}")

        assertEquals(0, PackReader(packFile()).readIfChanged()!!.size)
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

        assertEquals(2, reader.readIfChanged()!!.size)
    }

    @Test
    fun skipsDamagedEmotes() {
        val damaged = listOf(
            "null",
            "3",
            "\"not an emote\"",
            "[]",
            "{}",
            emoteJson("NoUrl").replace("imageUrl", "other"),
            emoteJson("NullType").replace("\"png\"", "null"),
            emoteJson("NumberId").replace("\"1\"", "1"),
        )
        packFile().writeText(
            """{"emotes": [${emoteJson("Kappa")}, ${damaged.joinToString()}, ${emoteJson("PogChamp")}]}"""
        )

        val emotes = PackReader(packFile()).readIfChanged()!!

        assertEquals(listOf("Kappa", "PogChamp"), emotes.map { it.code })
    }
}
