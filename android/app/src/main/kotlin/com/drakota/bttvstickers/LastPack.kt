package com.drakota.bttvstickers

import android.content.Context

private const val PREFERENCES_NAME = "keyboard"
private const val LAST_PACK_KEY = "last_pack"

/** Remembers the pack that was last used in the keyboard. */
class LastPack(context: Context) {
    private val preferences = context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    var id: String?
        get() = preferences.getString(LAST_PACK_KEY, null)
        set(value) = preferences.edit().putString(LAST_PACK_KEY, value).apply()
}

/** The last used pack, or the first one when it was deleted. */
fun packToShow(packs: List<Pack>, lastId: String?): Pack = packs.find { it.id == lastId } ?: packs.first()
