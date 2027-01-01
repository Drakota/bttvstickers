package com.drakota.bttvstickers

import android.content.Context

const val KEYBOARD_PREFERENCES = "keyboard"
private const val LAST_PACK_KEY = "last_pack"

/** Remembers the pack that was last used in the keyboard, or [RECENT_ID] for the recent emotes. */
class LastPack(context: Context) {
    private val preferences = context.getSharedPreferences(KEYBOARD_PREFERENCES, Context.MODE_PRIVATE)

    var id: String?
        get() = preferences.getString(LAST_PACK_KEY, null)
        set(value) = preferences.edit().putString(LAST_PACK_KEY, value).apply()
}

/** The last used pack, or the first one when it was deleted. */
fun packToShow(packs: List<Pack>, lastId: String?): Pack = packs.find { it.id == lastId } ?: packs.first()
