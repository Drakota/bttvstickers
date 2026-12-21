package com.drakota.bttvstickers

import org.json.JSONObject

data class Emote(
    val id: String,
    val code: String,
    val imageType: String,
    val imageUrl: String,
) {
    companion object {
        fun fromJson(json: JSONObject): Emote? {
            return Emote(
                id = json.string("id") ?: return null,
                code = json.string("code") ?: return null,
                imageType = json.string("imageType") ?: return null,
                imageUrl = json.string("imageUrl") ?: return null,
            )
        }

        // Android's getString would turn a number or an object into text
        private fun JSONObject.string(key: String): String? = opt(key) as? String
    }
}
