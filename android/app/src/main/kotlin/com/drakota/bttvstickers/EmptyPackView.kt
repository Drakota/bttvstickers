package com.drakota.bttvstickers

import android.content.Context
import android.util.AttributeSet
import android.view.LayoutInflater
import android.view.View
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import androidx.annotation.StringRes

class EmptyPackView(context: Context, attrs: AttributeSet?) : FrameLayout(context, attrs) {
    private val content: LinearLayout
    private val sideBySideHeight = resources.getDimensionPixelSize(R.dimen.empty_pack_side_by_side_height)

    init {
        LayoutInflater.from(context).inflate(R.layout.empty_pack, this, true)
        content = getChildAt(0) as LinearLayout
        val padding = resources.getDimensionPixelSize(R.dimen.keyboard_gap)
        setPadding(padding, padding, padding, padding)
    }

    fun setHint(@StringRes hint: Int) = findViewById<TextView>(R.id.EmptyPackHint).setText(hint)

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val width = MeasureSpec.getSize(widthMeasureSpec)
        val height = MeasureSpec.getSize(heightMeasureSpec)
        content.orientation = if (height < sideBySideHeight) LinearLayout.HORIZONTAL else LinearLayout.VERTICAL

        // Shrinks rather than gets cut off on the shortest keyboards or with large text
        val unbounded = MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED)
        content.measure(unbounded, unbounded)
        val scale = scaleToFit(
            content.measuredWidth, content.measuredHeight,
            width - paddingLeft - paddingRight, height - paddingTop - paddingBottom,
        )
        content.scaleX = scale
        content.scaleY = scale

        setMeasuredDimension(
            View.resolveSize(width, widthMeasureSpec),
            View.resolveSize(height, heightMeasureSpec),
        )
    }
}
