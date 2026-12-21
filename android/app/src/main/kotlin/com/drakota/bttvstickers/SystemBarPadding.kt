package com.drakota.bttvstickers

import android.view.View
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat

// With gesture navigation, Android 13 and later draw their hide and switch keyboard buttons
// inside the keyboard's window and report them as caption bar insets.
fun View.padForSystemBars() {
    ViewCompat.setOnApplyWindowInsetsListener(this) { view, insets ->
        val bars = insets.getInsets(
            WindowInsetsCompat.Type.navigationBars() or
                WindowInsetsCompat.Type.captionBar() or
                WindowInsetsCompat.Type.displayCutout()
        )
        view.setPadding(bars.left, 0, bars.right, bars.bottom)
        insets
    }
}
