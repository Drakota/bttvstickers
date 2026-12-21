package com.drakota.bttvstickers

import java.io.File
import java.util.UUID
import java.util.concurrent.TimeUnit

/** Gives each sent sticker its own file, so quick sends don't overwrite each other. */
class StickerCache(
    private val dir: File,
    private val now: () -> Long = System::currentTimeMillis,
) {
    companion object {
        // Also matches the single "cached_sticker.<type>" file older versions wrote.
        const val FILE_PREFIX = "cached_sticker"

        // The receiving app can read the file well after the commit (e.g. while it uploads),
        // so a sticker is only removed once it is clearly no longer needed.
        val STALE_AFTER_MS = TimeUnit.HOURS.toMillis(1)
    }

    fun newFile(imageType: String): File {
        removeStale()
        val extension = imageType.filter { it.isLetterOrDigit() }
        return File(dir, "${FILE_PREFIX}_${UUID.randomUUID()}.$extension")
    }

    fun removeStale() {
        val cutoff = now() - STALE_AFTER_MS
        dir.listFiles()
            ?.filter { it.isFile && it.name.startsWith(FILE_PREFIX) && it.lastModified() < cutoff }
            ?.forEach { it.delete() }
    }
}
