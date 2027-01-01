package com.drakota.bttvstickers

import org.json.JSONObject

data class Pack(
    val id: String,
    val name: String,
    val emotes: List<Emote>,
) {
    companion object {
        // The same as in the app, for when nothing was saved or up to 2.2.0, when there was only one pack.
        private const val FIRST_ID = "first"
        private const val FIRST_NAME = "Your pack"

        fun first(emotes: List<Emote> = emptyList()) = Pack(FIRST_ID, FIRST_NAME, emotes)

        fun fromJson(json: JSONObject): Pack? {
            return Pack(
                id = json.string("id") ?: return null,
                name = json.string("name") ?: return null,
                emotes = json.optJSONArray("emotes").mapObjects(Emote::fromJson),
            )
        }
    }
}
