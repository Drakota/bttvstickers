package com.drakota.bttvstickers

private const val ANY_SUBTYPE = "/*"
private const val ANY_TYPE = "*/*"

// ClipDescription.compareMimeTypes does the same, but is a stub in local unit tests.
fun acceptsMimeType(acceptedTypes: Array<String>, mimeType: String): Boolean = acceptedTypes.any {
    it == ANY_TYPE ||
        it.equals(mimeType, ignoreCase = true) ||
        (it.endsWith(ANY_SUBTYPE) && mimeType.startsWith(it.removeSuffix("*"), ignoreCase = true))
}

/** Chats only turn a name into its emote when it stands alone as a word. */
fun emoteText(code: String, textBefore: CharSequence?): String {
    val needsSpaceBefore = !textBefore.isNullOrEmpty() && !textBefore.last().isWhitespace()
    return (if (needsSpaceBefore) " " else "") + code + " "
}
