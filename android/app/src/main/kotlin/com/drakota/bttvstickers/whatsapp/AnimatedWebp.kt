package com.drakota.bttvstickers.whatsapp

import java.io.ByteArrayOutputStream

/** Joins still WebP images into one looping animated WebP, which Android itself can't write. */
class AnimatedWebp(private val size: Int) {
    private class Frame(val image: ByteArray, val durationMs: Int)

    private val frames = mutableListOf<Frame>()

    /** [stillWebp] has to be [size] pixels wide and tall. */
    fun addFrame(stillWebp: ByteArray, durationMs: Int) {
        frames.add(Frame(imageChunks(stillWebp), durationMs))
    }

    fun toByteArray(): ByteArray {
        val body = ByteArrayOutputStream()
        body.write("WEBP".toByteArray(Charsets.US_ASCII))
        body.writeChunk("VP8X", ByteArrayOutputStream().apply {
            writeInt(FLAG_ANIMATION or FLAG_ALPHA, 4)
            writeInt(size - 1, 3)
            writeInt(size - 1, 3)
        }.toByteArray())
        body.writeChunk("ANIM", ByteArrayOutputStream().apply {
            writeInt(TRANSPARENT, 4)
            writeInt(LOOP_FOREVER, 2)
        }.toByteArray())
        for (frame in frames) {
            body.writeChunk("ANMF", ByteArrayOutputStream().apply {
                writeInt(0, 3)
                writeInt(0, 3)
                writeInt(size - 1, 3)
                writeInt(size - 1, 3)
                writeInt(frame.durationMs, 3)
                write(FLAG_REPLACE_PREVIOUS_FRAME)
                write(frame.image)
            }.toByteArray())
        }
        return ByteArrayOutputStream().apply { writeChunk("RIFF", body.toByteArray()) }.toByteArray()
    }

    private fun imageChunks(webp: ByteArray): ByteArray {
        val chunks = ByteArrayOutputStream()
        var offset = RIFF_HEADER_SIZE
        while (offset + CHUNK_HEADER_SIZE <= webp.size) {
            val name = String(webp, offset, 4, Charsets.US_ASCII)
            val length = webp.readInt(offset + 4)
            // Chunks are padded to an even length.
            val end = minOf(offset + CHUNK_HEADER_SIZE + length + length % 2, webp.size)
            if (name in IMAGE_CHUNKS) chunks.write(webp, offset, end - offset)
            offset = end
        }
        require(chunks.size() > 0) { "Not a still WebP image" }
        return chunks.toByteArray()
    }

    private fun ByteArray.readInt(offset: Int): Int =
        (0 until 4).sumOf { (this[offset + it].toInt() and 0xFF) shl (8 * it) }

    private fun ByteArrayOutputStream.writeInt(value: Int, bytes: Int) {
        for (i in 0 until bytes) write(value shr (8 * i))
    }

    private fun ByteArrayOutputStream.writeChunk(name: String, data: ByteArray) {
        write(name.toByteArray(Charsets.US_ASCII))
        writeInt(data.size, 4)
        write(data)
        if (data.size % 2 == 1) write(0)
    }

    private companion object {
        const val RIFF_HEADER_SIZE = 12
        const val CHUNK_HEADER_SIZE = 8
        const val FLAG_ANIMATION = 0x02
        const val FLAG_ALPHA = 0x10
        const val FLAG_REPLACE_PREVIOUS_FRAME = 0x02
        const val TRANSPARENT = 0
        const val LOOP_FOREVER = 0
        val IMAGE_CHUNKS = setOf("ALPH", "VP8 ", "VP8L")
    }
}
