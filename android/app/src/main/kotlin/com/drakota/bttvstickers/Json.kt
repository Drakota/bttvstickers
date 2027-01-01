package com.drakota.bttvstickers

import org.json.JSONArray
import org.json.JSONObject

/** Skips the entries that are damaged. Empty without an array. */
fun <T : Any> JSONArray?.mapObjects(transform: (JSONObject) -> T?): List<T> {
    if (this == null) return emptyList()
    return (0 until length()).mapNotNull { index -> optJSONObject(index)?.let(transform) }
}

// Android's getString would turn a number or an object into text
fun JSONObject.string(key: String): String? = opt(key) as? String
