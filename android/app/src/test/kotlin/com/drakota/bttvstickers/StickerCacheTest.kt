package com.drakota.bttvstickers

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class StickerCacheTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val now = 10 * StickerCache.STALE_AFTER_MS

    private fun cache() = StickerCache(folder.root) { now }

    @Test
    fun givesEachStickerItsOwnFile() {
        val first = cache().newFile("png")
        val second = cache().newFile("png")
        val gif = cache().newFile("gif")

        assertNotEquals(first, second)
        assertNotEquals(first.nameWithoutExtension, gif.nameWithoutExtension)
        assertEquals("png", first.extension)
        assertEquals("gif", gif.extension)
        assertEquals(folder.root, first.parentFile)
    }

    @Test
    fun keepsTheFileInsideTheCache() {
        val file = cache().newFile("../png")

        assertEquals(folder.root, file.parentFile)
        assertEquals("png", file.extension)
    }

    @Test
    fun removesOnlyStaleStickers() {
        val stale = folder.newFile("${StickerCache.FILE_PREFIX}_old.png")
        stale.setLastModified(now - StickerCache.STALE_AFTER_MS - 1)
        val legacy = folder.newFile("${StickerCache.FILE_PREFIX}.gif")
        legacy.setLastModified(now - StickerCache.STALE_AFTER_MS - 1)
        val recent = folder.newFile("${StickerCache.FILE_PREFIX}_recent.png")
        recent.setLastModified(now - 1)
        val unrelated = folder.newFile("other.png")
        unrelated.setLastModified(now - StickerCache.STALE_AFTER_MS - 1)
        val pack = folder.newFile("pack.json")
        pack.setLastModified(now - StickerCache.STALE_AFTER_MS - 1)
        val subfolder = folder.newFolder("${StickerCache.FILE_PREFIX}_folder")
        subfolder.setLastModified(now - StickerCache.STALE_AFTER_MS - 1)

        cache().newFile("png")

        assertFalse(stale.exists())
        assertFalse(legacy.exists())
        assertTrue(recent.exists())
        assertTrue(unrelated.exists())
        assertTrue(pack.exists())
        assertTrue(subfolder.exists())
    }
}
