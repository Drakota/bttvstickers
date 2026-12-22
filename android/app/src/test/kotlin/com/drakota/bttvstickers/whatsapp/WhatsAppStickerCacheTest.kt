package com.drakota.bttvstickers.whatsapp

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import java.io.File
import java.io.IOException

class WhatsAppStickerCacheTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val dir by lazy { File(folder.root, "stickers") }
    private val webp = byteArrayOf(1, 2, 3)

    private fun WhatsAppStickerCache.sticker(imageUrl: String, convert: () -> ByteArray?) =
        getOrCreate(imageUrl, onFailure = { throw AssertionError("Failed", it) }, convert)

    @Test
    fun convertsAnEmoteOnce() {
        val first = WhatsAppStickerCache(dir).sticker("catJAM") { webp }!!
        val second = WhatsAppStickerCache(dir).sticker("catJAM") { throw AssertionError("Converted again") }

        assertEquals(first, second)
        assertArrayEquals(webp, first.readBytes())
        assertEquals("webp", first.extension)
    }

    @Test
    fun keepsEmotesApart() {
        val cache = WhatsAppStickerCache(dir)

        assertNotEquals(cache.sticker("catJAM") { webp }, cache.sticker("ratJAM") { webp })
    }

    @Test
    fun hasNoStickerForStillEmotes() {
        assertNull(WhatsAppStickerCache(dir).sticker("still") { null })
        assertTrue(dir.listFiles().orEmpty().isEmpty())
    }

    @Test
    fun hasNoStickerWhenTheConversionFails() {
        val failures = listOf(IOException(), IllegalArgumentException(), IndexOutOfBoundsException(), OutOfMemoryError())
        val reported = mutableListOf<Throwable>()

        for (failure in failures) {
            assertNull(WhatsAppStickerCache(dir).getOrCreate("broken", reported::add) { throw failure })
        }

        assertEquals(failures, reported)
        assertTrue(dir.listFiles().orEmpty().isEmpty())
    }

    @Test
    fun hasNoStickerWhenItCannotBeSaved() {
        dir.writeText("A file where the folder should be")
        val reported = mutableListOf<Throwable>()

        assertNull(WhatsAppStickerCache(dir).getOrCreate("catJAM", reported::add) { webp })
        assertEquals(1, reported.size)
    }

    @Test
    fun triesAgainAfterAFailure() {
        val cache = WhatsAppStickerCache(dir)
        cache.getOrCreate("catJAM", onFailure = {}) { throw IOException() }

        assertArrayEquals(webp, cache.sticker("catJAM") { webp }!!.readBytes())
    }

    @Test
    fun stopsWhenTheSendIsCancelled() {
        assertThrows(InterruptedException::class.java) {
            WhatsAppStickerCache(dir).sticker("catJAM") { throw InterruptedException() }
        }
    }

    @Test
    fun removesTheLeastRecentlyUsed() {
        val cache = WhatsAppStickerCache(dir, maxStickers = 2)
        val used = cache.sticker("used") { webp }!!
        val unused = cache.sticker("unused") { webp }!!
        used.setLastModified(1_000)
        unused.setLastModified(2_000)

        cache.sticker("used") { webp }
        val new = cache.sticker("new") { webp }!!

        assertTrue(used.exists())
        assertFalse(unused.exists())
        assertTrue(new.exists())
    }
}
