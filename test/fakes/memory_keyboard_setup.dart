import 'dart:async';

import 'package:bttvstickers/models/keyboard_status.dart';
import 'package:bttvstickers/services/keyboard_setup.dart';
import 'package:flutter/services.dart';

/// A phone whose keyboard settings are changed by the test.
class MemoryKeyboardSetup implements KeyboardSetup {
  MemoryKeyboardSetup([this._current = const KeyboardStatus()]);

  final _changes = StreamController<KeyboardStatus>.broadcast();
  final calls = <String>[];
  bool failSettings = false;
  KeyboardStatus _current;

  void change(KeyboardStatus status) {
    _current = status;
    _changes.add(status);
  }

  void fail(Object error) => _changes.addError(error);

  @override
  Stream<KeyboardStatus> get status async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<void> openKeyboardSettings() async {
    calls.add('settings');
    if (failSettings) throw PlatformException(code: 'no_keyboard_settings');
  }

  @override
  Future<void> showKeyboardChooser() async => calls.add('chooser');
}
