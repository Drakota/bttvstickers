package com.drakota.bttvstickers

import org.junit.Assert.assertEquals
import org.junit.Test

class LastPackTest {
    private val first = Pack("1", "First", emptyList())
    private val second = Pack("2", "Second", emptyList())

    @Test
    fun showsTheLastUsedPack() {
        assertEquals(second, packToShow(listOf(first, second), "2"))
    }

    @Test
    fun showsTheFirstPackWhenNoneWasUsed() {
        assertEquals(first, packToShow(listOf(first, second), null))
    }

    @Test
    fun showsTheFirstPackWhenTheLastOneWasDeleted() {
        assertEquals(first, packToShow(listOf(first), "2"))
    }
}
