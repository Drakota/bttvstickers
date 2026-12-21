package com.drakota.bttvstickers

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class EmoteTextTest {
    @Test
    fun rejectsImagesWhenTheFieldDeclaresNothing() {
        assertFalse(acceptsMimeType(emptyArray(), "image/png"))
    }

    @Test
    fun acceptsImagesTheFieldDeclares() {
        assertTrue(acceptsMimeType(arrayOf("image/gif", "image/png"), "image/png"))
        assertTrue(acceptsMimeType(arrayOf("image/PNG"), "image/png"))
        assertTrue(acceptsMimeType(arrayOf("image/*"), "image/gif"))
        assertTrue(acceptsMimeType(arrayOf("*/*"), "image/gif"))
    }

    @Test
    fun rejectsImagesOfAnotherType() {
        assertFalse(acceptsMimeType(arrayOf("image/png"), "image/gif"))
        assertFalse(acceptsMimeType(arrayOf("text/*", "video/mp4"), "image/png"))
        assertFalse(acceptsMimeType(arrayOf("image/pn"), "image/png"))
    }

    @Test
    fun typesTheNameAsAWordOfItsOwn() {
        assertEquals("monkaS ", emoteText("monkaS", ""))
        assertEquals("monkaS ", emoteText("monkaS", null))
        assertEquals("monkaS ", emoteText("monkaS", "hello "))
        assertEquals("monkaS ", emoteText("monkaS", "\n"))
        assertEquals(" monkaS ", emoteText("monkaS", "hello"))
    }

    @Test
    fun keepsConsecutiveNamesApart() {
        val first = emoteText("monkaS", "")

        assertEquals("monkaS catJAM ", first + emoteText("catJAM", first))
    }
}
