package com.drakota.bttvstickers.whatsapp

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class AnimatedWebpTest {
    private fun hex(value: String) =
        value.filterNot { it.isWhitespace() }.chunked(2).map { it.toInt(16).toByte() }.toByteArray()

    // RIFF header, VP8X, a 3 byte ALPH chunk (padded) and a 2 byte VP8 chunk.
    private val still = hex(
        "52494646 28000000 57454250" +
            "56503858 0A000000 10000000 FF0100 FF0100" +
            "414C5048 03000000 010203 00" +
            "56503820 02000000 0405"
    )

    @Test
    fun writesALoopingAnimationWithTheImageOfEachFrame() {
        val webp = AnimatedWebp(512).apply { addFrame(still, 100) }.toByteArray()

        assertArrayEquals(
            hex(
                "52494646 52000000 57454250" +
                    "56503858 0A000000 12000000 FF0100 FF0100" +
                    "414E494D 06000000 00000000 0000" +
                    "414E4D46 26000000 000000 000000 FF0100 FF0100 640000 02" +
                    "414C5048 03000000 010203 00" +
                    "56503820 02000000 0405"
            ),
            webp
        )
    }

    @Test
    fun keepsEveryFrame() {
        val one = AnimatedWebp(512).apply { addFrame(still, 100) }.toByteArray()
        val three = AnimatedWebp(512).apply { repeat(3) { addFrame(still, 100) } }.toByteArray()

        val frameSize = 8 + 16 + 12 + 10
        assertEquals(one.size + 2 * frameSize, three.size)
    }

    @Test
    fun refusesDataWithoutAnImage() {
        assertThrows(IllegalArgumentException::class.java) {
            AnimatedWebp(512).addFrame(hex("52494646 04000000 57454250"), 100)
        }
    }
}
