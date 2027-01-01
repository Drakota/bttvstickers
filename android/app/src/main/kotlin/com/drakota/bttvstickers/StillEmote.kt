package com.drakota.bttvstickers

import android.graphics.drawable.Animatable
import android.graphics.drawable.Drawable
import android.view.View
import android.widget.ImageView
import com.bumptech.glide.load.DataSource
import com.bumptech.glide.load.engine.GlideException
import com.bumptech.glide.load.resource.gif.GifDrawable
import com.bumptech.glide.request.RequestListener
import com.bumptech.glide.request.target.Target

/** Shows an animated emote as a still picture, with a badge that tells it's animated. */
class StillEmote(private val imageView: ImageView, private val badge: View) : RequestListener<Drawable> {
    override fun onResourceReady(
        resource: Drawable,
        model: Any,
        target: Target<Drawable>?,
        dataSource: DataSource,
        isFirstResource: Boolean,
    ): Boolean {
        val isAnimated = if (resource is GifDrawable) resource.frameCount > 1 else resource is Animatable
        if (!isAnimated) return false
        badge.visibility = View.VISIBLE
        // Glide starts the animations it shows itself, so this takes its place.
        imageView.setImageDrawable(resource)
        return true
    }

    override fun onLoadFailed(
        e: GlideException?,
        model: Any?,
        target: Target<Drawable>,
        isFirstResource: Boolean,
    ): Boolean = false
}
