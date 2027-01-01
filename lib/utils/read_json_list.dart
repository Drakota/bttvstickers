import 'package:flutter/foundation.dart';

/// Reads what it can of a saved list: a damaged entry is skipped rather than
/// losing the rest. Empty when [json] isn't a list.
List<T> readJsonList<T>(
  Object? json,
  T Function(Map<String, dynamic> json) fromJson,
) {
  if (json is! List<dynamic>) return [];
  final entries = <T>[];
  for (final entry in json) {
    try {
      entries.add(fromJson(entry as Map<String, dynamic>));
    } on TypeError {
      debugPrint('Ignoring a saved entry that can\'t be read: $entry');
    }
  }
  return entries;
}
