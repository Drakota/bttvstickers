import 'package:bttvstickers/models/keyboard_status.dart';
import 'package:flutter/services.dart';

/// The phone's own screens and settings for turning the keyboard on.
abstract interface class KeyboardSetup {
  /// Starts with the current status, then follows its changes.
  Stream<KeyboardStatus> get status;

  Future<void> openKeyboardSettings();

  Future<void> showKeyboardChooser();
}

class PlatformKeyboardSetup implements KeyboardSetup {
  static const _name = 'com.drakota.bttvstickers/keyboard_setup';
  static const _methods = MethodChannel('$_name/methods');
  static const _status = EventChannel('$_name/status');

  @override
  Stream<KeyboardStatus> get status =>
      _status.receiveBroadcastStream().map((event) {
        final status = event as Map<Object?, Object?>;
        return KeyboardStatus(
          isEnabled: status['isEnabled'] as bool,
          isSelected: status['isSelected'] as bool,
        );
      });

  @override
  Future<void> openKeyboardSettings() =>
      _methods.invokeMethod<void>('openKeyboardSettings');

  @override
  Future<void> showKeyboardChooser() =>
      _methods.invokeMethod<void>('showKeyboardChooser');
}
