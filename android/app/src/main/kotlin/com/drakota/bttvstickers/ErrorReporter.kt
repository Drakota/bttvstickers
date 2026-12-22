package com.drakota.bttvstickers

import android.util.Log
import com.google.firebase.crashlytics.FirebaseCrashlytics
import com.google.firebase.crashlytics.recordException

private const val TAG = "StickerInputMethod"

/** Reports an error the keyboard recovered from. Never pass anything from the text field. */
fun reportHandledError(error: Throwable, reason: String, imageUrl: String) {
    Log.w(TAG, "Error $reason", error)
    FirebaseCrashlytics.getInstance().recordException(error) {
        key("reason", reason)
        key("image_url", imageUrl)
    }
}
