package com.drakota.bttvstickers

import kotlin.math.max
import kotlin.math.min

fun columnsFor(width: Int, cellWidth: Int, atLeast: Int): Int = max(atLeast, width / cellWidth)

fun scaleToFit(width: Int, height: Int, availableWidth: Int, availableHeight: Int): Float {
    if (width <= 0 || height <= 0) return 1f
    val room = min(availableWidth.toFloat() / width, availableHeight.toFloat() / height)
    return room.coerceIn(0f, 1f)
}
