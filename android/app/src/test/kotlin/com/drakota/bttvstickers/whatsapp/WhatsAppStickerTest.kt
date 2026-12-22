package com.drakota.bttvstickers.whatsapp

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class WhatsAppStickerTest {
    @Test
    fun isWantedForGifsWhenTheFieldNamesTheType() {
        assertTrue(WhatsAppSticker.isWanted(arrayOf("image/gif", "image/webp.wasticker"), "gif"))
    }

    @Test
    fun isNotWantedForStillEmotes() {
        assertFalse(WhatsAppSticker.isWanted(arrayOf("image/png", "image/webp.wasticker"), "png"))
    }

    @Test
    fun isNotWantedByOtherApps() {
        assertFalse(WhatsAppSticker.isWanted(emptyArray(), "gif"))
        assertFalse(WhatsAppSticker.isWanted(arrayOf("image/gif", "image/webp"), "gif"))
        assertFalse(WhatsAppSticker.isWanted(arrayOf("image/*"), "gif"))
        assertFalse(WhatsAppSticker.isWanted(arrayOf("*/*"), "gif"))
    }
}
