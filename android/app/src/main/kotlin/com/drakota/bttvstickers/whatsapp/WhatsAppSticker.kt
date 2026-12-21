package com.drakota.bttvstickers.whatsapp

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.RectF
import android.os.Build
import com.bumptech.glide.Glide
import com.bumptech.glide.gifdecoder.GifDecoder
import com.bumptech.glide.gifdecoder.StandardGifDecoder
import com.bumptech.glide.load.resource.gif.GifBitmapProvider
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException

/** Turns a GIF into an animated sticker that follows WhatsApp's rules. */
class WhatsAppSticker(private val context: Context) {
    private class Attempt(val frameStep: Int, val quality: Int)

    private val still = Bitmap.createBitmap(SIZE, SIZE, Bitmap.Config.ARGB_8888)
    private val canvas = Canvas(still)
    private val paint = Paint(Paint.FILTER_BITMAP_FLAG)

    /** Can take seconds, so call it off the main thread. Returns null when the GIF isn't animated. */
    @Throws(IOException::class, InterruptedException::class)
    fun fromGif(gif: File): ByteArray? {
        val bytes = gif.readBytes()
        if (decode(bytes).frameCount < 2) return null
        return ATTEMPTS.firstNotNullOfOrNull { encode(bytes, it) }
            ?: throw IOException("The animation doesn't fit in a WhatsApp sticker")
    }

    private fun decode(bytes: ByteArray): GifDecoder {
        val decoder = StandardGifDecoder(GifBitmapProvider(Glide.get(context).bitmapPool))
        if (decoder.read(bytes) != GifDecoder.STATUS_OK) throw IOException("Couldn't read the GIF")
        return decoder
    }

    /** Returns null when the sticker would be too big. */
    private fun encode(bytes: ByteArray, attempt: Attempt): ByteArray? {
        val decoder = decode(bytes)
        try {
            val webp = AnimatedWebp(SIZE)
            var imageBytes = 0
            var stickerFrames = 0
            var gifFrames = 0
            var totalMs = 0
            while (gifFrames < decoder.frameCount && totalMs < MAX_DURATION_MS) {
                if (Thread.interrupted()) throw InterruptedException()
                var durationMs = 0
                val group = minOf(attempt.frameStep, decoder.frameCount - gifFrames)
                for (position in 0 until group) {
                    // Frames build on each other, so the skipped ones still have to be decoded.
                    decoder.advance()
                    val frame = decoder.nextFrame ?: throw IOException("Couldn't read a GIF frame")
                    if (position == 0) draw(frame)
                    frame.recycle()
                    durationMs += decoder.nextDelay
                }
                gifFrames += group
                durationMs = durationMs.coerceAtMost(MAX_DURATION_MS - totalMs).coerceAtLeast(MIN_FRAME_MS)
                totalMs += durationMs

                val image = compress(attempt.quality)
                webp.addFrame(image, durationMs)
                imageBytes += image.size
                stickerFrames++

                val progress = maxOf(
                    gifFrames.toFloat() / decoder.frameCount,
                    totalMs.toFloat() / MAX_DURATION_MS,
                )
                val clearlyTooBig = stickerFrames >= FRAMES_TO_JUDGE &&
                    imageBytes / progress > MAX_BYTES * TOO_BIG_MARGIN
                if (clearlyTooBig || imageBytes > MAX_BYTES) return null
            }
            return webp.toByteArray().takeIf { it.size <= MAX_BYTES }
        } finally {
            decoder.clear()
        }
    }

    private fun draw(frame: Bitmap) {
        val scale = SIZE.toFloat() / maxOf(frame.width, frame.height)
        val left = (SIZE - frame.width * scale) / 2
        val top = (SIZE - frame.height * scale) / 2
        canvas.drawColor(0, PorterDuff.Mode.CLEAR)
        canvas.drawBitmap(frame, null, RectF(left, top, SIZE - left, SIZE - top), paint)
    }

    private fun compress(quality: Int): ByteArray {
        val format = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Bitmap.CompressFormat.WEBP_LOSSY
        } else {
            @Suppress("DEPRECATION")
            Bitmap.CompressFormat.WEBP
        }
        return ByteArrayOutputStream().also { still.compress(format, quality, it) }.toByteArray()
    }

    companion object {
        const val MIME_TYPE = "image/webp.wasticker"

        // Only fields that name the type want it. One that takes any image is better off with the GIF.
        fun isWanted(acceptedTypes: Array<String>, imageType: String): Boolean =
            imageType == "gif" && MIME_TYPE in acceptedTypes

        // Limits from https://github.com/WhatsApp/stickers/blob/main/Android/README.md
        private const val SIZE = 512
        private const val MAX_BYTES = 500_000
        private const val MAX_DURATION_MS = 10_000
        private const val MIN_FRAME_MS = 8

        private const val FRAMES_TO_JUDGE = 10
        private const val TOO_BIG_MARGIN = 1.2f

        // From the best looking to the smallest.
        private val ATTEMPTS = listOf(
            Attempt(frameStep = 1, quality = 75),
            Attempt(frameStep = 1, quality = 40),
            Attempt(frameStep = 2, quality = 40),
            Attempt(frameStep = 2, quality = 20),
            Attempt(frameStep = 3, quality = 30),
            Attempt(frameStep = 3, quality = 15),
            Attempt(frameStep = 4, quality = 20),
            Attempt(frameStep = 6, quality = 10),
            Attempt(frameStep = 10, quality = 5),
        )
    }
}
