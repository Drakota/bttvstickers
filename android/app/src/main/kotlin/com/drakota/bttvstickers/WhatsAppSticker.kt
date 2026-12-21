package com.drakota.bttvstickers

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
    class Result(val webp: ByteArray, val frames: Int, val gifFrames: Int, val quality: Int)

    private class Attempt(val frameStep: Int, val quality: Int)

    private val still = Bitmap.createBitmap(SIZE, SIZE, Bitmap.Config.ARGB_8888)
    private val canvas = Canvas(still)
    private val paint = Paint(Paint.FILTER_BITMAP_FLAG)

    /** Slow, so call it off the main thread. Returns null when the GIF has a single frame. */
    @Throws(IOException::class)
    fun fromGif(gif: File): Result? {
        val bytes = gif.readBytes()
        if (decode(bytes).frameCount < 2) return null
        for (attempt in ATTEMPTS) {
            val webp = encode(bytes, attempt)
            if (webp != null) return webp
        }
        throw IOException("The animation doesn't fit in a WhatsApp sticker")
    }

    private fun decode(bytes: ByteArray): GifDecoder {
        val decoder = StandardGifDecoder(GifBitmapProvider(Glide.get(context).bitmapPool))
        if (decoder.read(bytes) != GifDecoder.STATUS_OK) throw IOException("Couldn't read the GIF")
        return decoder
    }

    private fun encode(bytes: ByteArray, attempt: Attempt): Result? {
        val decoder = decode(bytes)
        try {
            val webp = AnimatedWebp(SIZE)
            var written = 0
            var frames = 0
            var totalMs = 0
            var index = 0
            while (index < decoder.frameCount && totalMs < MAX_DURATION_MS) {
                if (Thread.interrupted()) throw InterruptedException()
                decoder.advance()
                val frame = decoder.nextFrame ?: throw IOException("Couldn't read GIF frame $index")
                draw(frame)
                frame.recycle()
                var durationMs = decoder.nextDelay
                index++
                repeat(attempt.frameStep - 1) {
                    if (index < decoder.frameCount) {
                        decoder.advance()
                        // Later frames build on this one, so it has to be decoded even when it's skipped.
                        decoder.nextFrame?.recycle()
                        durationMs += decoder.nextDelay
                        index++
                    }
                }
                durationMs = durationMs.coerceAtMost(MAX_DURATION_MS - totalMs).coerceAtLeast(MIN_FRAME_MS)
                val image = compress(attempt.quality)
                webp.addFrame(image, durationMs)
                written += image.size
                // Gives up early on an attempt that is clearly going to be too big.
                val progress = maxOf(
                    index.toFloat() / decoder.frameCount,
                    (totalMs + durationMs).toFloat() / MAX_DURATION_MS,
                )
                val tooBig = frames >= FRAMES_TO_JUDGE && written / progress > MAX_BYTES * CLEARLY_TOO_BIG
                if (written > MAX_BYTES || tooBig) return null
                totalMs += durationMs
                frames++
            }
            val result = webp.toByteArray()
            if (result.size > MAX_BYTES) return null
            return Result(result, frames, decoder.frameCount, attempt.quality)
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
        /** Only WhatsApp's text field asks for this type. Plain image/webp isn't taken as a sticker. */
        const val MIME_TYPE = "image/webp.wasticker"

        // From https://github.com/WhatsApp/stickers/blob/main/Android/README.md
        private const val SIZE = 512
        private const val MAX_BYTES = 500 * 1000
        private const val MAX_DURATION_MS = 10_000
        private const val MIN_FRAME_MS = 8

        private const val FRAMES_TO_JUDGE = 10
        private const val CLEARLY_TOO_BIG = 1.2f

        // From the best looking to the smallest.
        private val ATTEMPTS = listOf(
            Attempt(1, 75), Attempt(1, 40), Attempt(2, 40), Attempt(2, 20), Attempt(3, 30), Attempt(3, 15),
            Attempt(4, 20), Attempt(6, 10), Attempt(10, 5),
        )
    }
}
