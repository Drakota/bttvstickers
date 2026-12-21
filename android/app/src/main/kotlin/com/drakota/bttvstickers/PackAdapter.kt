package com.drakota.bttvstickers

import android.content.Context
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.ImageView
import com.bumptech.glide.Glide


class PackAdapter(var context: Context, var emotes: List<Emote>, var commitContent: (emote: Emote) -> Unit) : BaseAdapter() {
    private val inflator: LayoutInflater = LayoutInflater.from(context)

    fun updateEmotes(emotes: List<Emote>) {
        this.emotes = emotes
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
        Glide.with(context).load(emote.imageUrl).into(imageView)
        return view
    }
}
