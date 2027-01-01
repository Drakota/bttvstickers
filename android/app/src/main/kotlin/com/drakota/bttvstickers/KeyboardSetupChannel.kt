package com.drakota.bttvstickers

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.provider.Settings
import android.view.inputmethod.InputMethodManager
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Tells the app's setup screen where the keyboard stands on this phone, and opens the system screens for it. */
class KeyboardSetupChannel(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val methods = MethodChannel(messenger, "$NAME/methods").also { it.setMethodCallHandler(this) }
    private val status = EventChannel(messenger, "$NAME/status").also { it.setStreamHandler(this) }
    private val inputMethodManager = activity.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
    private var events: EventChannel.EventSink? = null

    // The choice can be saved just after the keyboard chooser closes.
    private val inputMethodReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = sendStatus()
    }

    fun sendStatus() {
        events?.success(mapOf("isEnabled" to isEnabled(), "isSelected" to isSelected()))
    }

    fun dispose() {
        stopListening()
        methods.setMethodCallHandler(null)
        status.setStreamHandler(null)
    }

    private fun isEnabled() =
        inputMethodManager.enabledInputMethodList.any { it.packageName == activity.packageName }

    private fun isSelected(): Boolean {
        val selectedPackage = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            inputMethodManager.currentInputMethodInfo?.packageName
        } else {
            Settings.Secure.getString(activity.contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD)
                ?.let(ComponentName::unflattenFromString)
                ?.packageName
        }
        return selectedPackage == activity.packageName
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openKeyboardSettings" -> try {
                activity.startActivity(Intent(Settings.ACTION_INPUT_METHOD_SETTINGS))
                result.success(null)
            } catch (e: ActivityNotFoundException) {
                result.error("no_keyboard_settings", e.message, null)
            }
            "showKeyboardChooser" -> {
                inputMethodManager.showInputMethodPicker()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        stopListening()
        this.events = events
        ContextCompat.registerReceiver(
            activity,
            inputMethodReceiver,
            IntentFilter(Intent.ACTION_INPUT_METHOD_CHANGED),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        sendStatus()
    }

    override fun onCancel(arguments: Any?) = stopListening()

    private fun stopListening() {
        if (events == null) return
        events = null
        activity.unregisterReceiver(inputMethodReceiver)
    }

    private companion object {
        const val NAME = "com.drakota.bttvstickers/keyboard_setup"
    }
}
