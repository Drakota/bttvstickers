package com.drakota.bttvstickers

import android.content.Context
import android.util.AttributeSet
import android.view.LayoutInflater
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.TextView

/** One chip per pack, to switch between them. A single pack has one too, to get back from the recent emotes. */
class PackChipsView(context: Context, attrs: AttributeSet?) : HorizontalScrollView(context, attrs) {
    private val row = LinearLayout(context)

    var onPackSelected: (Pack) -> Unit = {}

    init {
        addView(row)
    }

    fun show(packs: List<Pack>, selected: Pack) {
        row.removeAllViews()
        for (pack in packs) {
            val chip = LayoutInflater.from(context).inflate(R.layout.pack_chip, row, false) as TextView
            chip.text = pack.name
            chip.isSelected = pack.id == selected.id
            chip.setOnClickListener { onPackSelected(pack) }
            row.addView(chip)
            if (chip.isSelected) scrollTo(chip)
        }
    }

    private fun scrollTo(chip: TextView) = post {
        smoothScrollTo(chip.left - (width - chip.width) / 2, 0)
    }
}
