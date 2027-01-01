import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

// Written next to the real file first, so a save is never seen half done
const _tempSuffix = '.tmp';

/// A JSON object saved as `<name>.json` in the app's documents folder.
class JsonFile {
  JsonFile(this._name, {this.directory = getApplicationDocumentsDirectory});

  final String _name;
  final Future<Directory> Function() directory;
  // Each write waits for the previous one, so an older save never lands last
  Future<void> _lastWrite = Future.value();

  Future<File> get _file async =>
      File('${(await directory()).path}/$_name.json');

  /// Null when the file was never saved. Empty when it isn't a JSON object, so
  /// a damaged file doesn't keep the app from starting.
  Future<Map<String, dynamic>?> read() async {
    await _lastWrite;
    return _readSaved();
  }

  Future<Map<String, dynamic>?> _readSaved() async {
    final file = await _file;
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is Map<String, dynamic>) return json;
      debugPrint('Ignoring ${file.path}: not a JSON object');
    } on FormatException catch (error) {
      debugPrint('Ignoring ${file.path}: $error');
    }
    return {};
  }

  /// Saves [json] as it is now, after any write still in progress.
  Future<void> write(Map<String, dynamic> json) {
    final contents = jsonEncode(json);
    return _afterLastWrite(() => _replace(contents));
  }

  /// Saves [changes] over the values already in the file, keeping the others.
  Future<void> update(Map<String, dynamic> changes) => _afterLastWrite(
    () async => _replace(jsonEncode({...?await _readSaved(), ...changes})),
  );

  Future<void> _afterLastWrite(Future<void> Function() save) {
    final write = _lastWrite.then((_) => save());
    // A failed write is the caller's to handle, and later writes still run
    _lastWrite = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }

  // The keyboard reads pack.json on its own, so the file is swapped in whole
  Future<void> _replace(String contents) async {
    final file = await _file;
    final temp = File('${file.path}$_tempSuffix');
    await temp.writeAsString(contents, flush: true);
    await temp.rename(file.path);
  }
}
