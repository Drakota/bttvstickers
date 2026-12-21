package com.drakota.bttvstickers

import org.junit.Assert.assertEquals
import org.junit.Test

class KeyboardLayoutTest {
    private val cell = 72
    private val minColumns = 5

    @Test
    fun keepsAtLeastTheMinimumColumns() {
        // A 320dp phone and a 360dp one, at 1x
        assertEquals(5, columnsFor(320, cell, minColumns))
        assertEquals(5, columnsFor(360, cell, minColumns))
        assertEquals(5, columnsFor(0, cell, minColumns))
    }

    @Test
    fun addsColumnsAsTheKeyboardWidens() {
        // A 411dp phone, a phone held sideways and a tablet
        assertEquals(5, columnsFor(411, cell, minColumns))
        assertEquals(11, columnsFor(800, cell, minColumns))
        assertEquals(17, columnsFor(1280, cell, minColumns))
    }

    @Test
    fun neverGrowsWhatFits() {
        assertEquals(1f, scaleToFit(100, 100, 200, 200), 0f)
        assertEquals(1f, scaleToFit(100, 100, 100, 100), 0f)
    }

    @Test
    fun shrinksToTheTightestSide() {
        assertEquals(0.5f, scaleToFit(400, 100, 200, 200), 0f)
        assertEquals(0.25f, scaleToFit(100, 400, 200, 100), 0f)
    }

    @Test
    fun handlesNothingToFit() {
        assertEquals(1f, scaleToFit(0, 0, 200, 200), 0f)
        assertEquals(0f, scaleToFit(100, 100, -8, 200), 0f)
    }
}
