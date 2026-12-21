package com.drakota.bttvstickers.whatsapp

import java.io.File
import java.io.IOException
import java.util.UUID

/** Keeps converted stickers, so only the first send of an emote waits for the conversion. */
class WhatsAppStickerCache(private val dir: File, private val maxStickers: Int = 50) {
    /** Returns null when there is no sticker to send, whatever went wrong. */
    fun getOrCreate(imageUrl: String, onFailure: (Throwable) -> Unit, convert: () -> ByteArray?): File? = try {
        findOrConvert(imageUrl, convert)
    } catch (e: InterruptedException) {
        // The send was cancelled, so there is nothing to fall back to.
        throw e
    } catch (e: Exception) {
        onFailure(e)
        null
    } catch (e: OutOfMemoryError) {
        onFailure(e)
        null
    }

    private fun findOrConvert(imageUrl: String, convert: () -> ByteArray?): File? {
        val sticker = File(dir, "${UUID.nameUUIDFromBytes(imageUrl.toByteArray())}.webp")
        if (sticker.exists()) {
            sticker.setLastModified(System.currentTimeMillis())
            return sticker
        }
        val webp = convert() ?: return null
        dir.mkdirs()
        // Renamed once complete, so a send that gets cut short never leaves half a sticker behind.
        val partial = File(dir, "${sticker.name}.partial")
        partial.writeBytes(webp)
        if (!partial.renameTo(sticker)) throw IOException("Couldn't save the sticker")
        removeOldest()
        return sticker
    }

    private fun removeOldest() {
        dir.listFiles().orEmpty()
            .sortedByDescending { it.lastModified() }
            .drop(maxStickers)
            .forEach { it.delete() }
    }
}
