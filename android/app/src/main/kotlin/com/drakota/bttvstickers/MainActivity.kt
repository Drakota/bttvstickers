package com.drakota.bttvstickers

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterActivity() {
    private var keyboardSetup: KeyboardSetupChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        keyboardSetup = KeyboardSetupChannel(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        keyboardSetup?.dispose()
        keyboardSetup = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    // The keyboard chooser is drawn over the app without pausing it, so only the focus
    // tells when it closes. Coming back from the system settings gives the focus back too.
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) keyboardSetup?.sendStatus()
    }
}
