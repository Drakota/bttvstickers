package com.drakota.bttvstickers

import android.content.Context
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.ImageView
import com.bumptech.glide.Glide


class PackAdapter(
    var context: Context,
    var emotes: List<Emote>,
    private val pauseAnimations: Boolean,
    var commitContent: (emote: Emote) -> Unit,
) : BaseAdapter() {
    private val SENDING_ALPHA = 0.3f

    private val inflator: LayoutInflater = LayoutInflater.from(context)
    private var sendingUrls: Set<String> = emptySet()

    fun updateEmotes(emotes: List<Emote>) {
        this.emotes = emotes
        notifyDataSetChanged()
    }

    fun updateSending(imageUrls: Set<String>) {
        if (imageUrls == sendingUrls) return
        sendingUrls = imageUrls
        notifyDataSetChanged()
    }

    override fun getCount(): Int {
        return emotes.size
    }

    override fun getItem(position: Int): Emote {
        return emotes[position]
    }

    override fun getItemId(position: Int): Long {
        return position.toLong()
    }

    override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
        val emote = emotes[position]
        val view = convertView ?: inflator.inflate(R.layout.emote, parent, false)

        view.contentDescription = emote.code
        view.setOnClickListener(View.OnClickListener { _ ->
            commitContent(emote)
            Utils.performHapticFeedback(context, 15)
            return@OnClickListener
        })

        val imageView = view.findViewById<ImageView>(R.id.EmoteImage)
        val badge = view.findViewById<View>(R.id.EmoteAnimatedBadge)
        badge.visibility = View.GONE
        Glide.with(context)
            .load(emote.imageUrl)
            .listener(if (pauseAnimations) StillEmote(imageView, badge) else null)
            .into(imageView)
        val isSending = emote.imageUrl in sendingUrls
        imageView.alpha = if (isSending) SENDING_ALPHA else 1f
        view.findViewById<View>(R.id.EmoteSending).visibility = if (isSending) View.VISIBLE else View.GONE
        return view
    }
}
