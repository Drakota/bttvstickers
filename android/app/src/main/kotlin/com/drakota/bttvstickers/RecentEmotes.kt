package com.drakota.bttvstickers

import android.content.Context

private const val RECENT_EMOTES_KEY = "recent_emotes"
private const val MAX_RECENT_EMOTES = 30

// Can't be taken by a pack, as the app gives them UUIDs, or "first" for the first one.
const val RECENT_ID = "recent"

/** Remembers the image links of the emotes that were last sent, the newest first. */
class RecentEmotes(context: Context) {
    private val preferences = context.getSharedPreferences(KEYBOARD_PREFERENCES, Context.MODE_PRIVATE)

    val imageUrls: List<String>
        get() = preferences.getString(RECENT_EMOTES_KEY, null)?.lines().orEmpty()

    fun add(emote: Emote) {
        val updated = withNewest(imageUrls, emote.imageUrl, MAX_RECENT_EMOTES)
        preferences.edit().putString(RECENT_EMOTES_KEY, updated.joinToString("\n")).apply()
    }
}

fun withNewest(imageUrls: List<String>, newest: String, limit: Int): List<String> =
    (listOf(newest) + (imageUrls - newest)).take(limit)

/** The recent emotes that are still in a pack, shown as if they were a pack of their own. */
fun recentPack(packs: List<Pack>, imageUrls: List<String>): Pack {
    val saved = packs.flatMap { it.emotes }.associateBy { it.imageUrl }
    return Pack(RECENT_ID, "", imageUrls.mapNotNull { saved[it] })
}
