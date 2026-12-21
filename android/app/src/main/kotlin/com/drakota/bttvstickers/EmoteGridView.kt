package com.drakota.bttvstickers

import android.content.Context
import android.util.AttributeSet
import android.widget.GridView

class EmoteGridView(context: Context, attrs: AttributeSet?) : GridView(context, attrs) {
    private val cellWidth = resources.getDimensionPixelSize(R.dimen.emote_cell_width)
    private val minColumns = resources.getInteger(R.integer.keyboard_min_columns)

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val columns = columnsFor(MeasureSpec.getSize(widthMeasureSpec), cellWidth, minColumns)
        if (columns != numColumns) numColumns = columns
        super.onMeasure(widthMeasureSpec, heightMeasureSpec)
    }
}
