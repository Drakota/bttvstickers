import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Where the app's errors are sent.
abstract interface class ErrorReporter {
  /// [fatal] is for errors nothing caught, the rest are ones the app handled.
  void report(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  });
}

class CrashlyticsErrorReporter implements ErrorReporter {
  @override
  void report(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) {
    FirebaseCrashlytics.instance
        .recordError(error, stack, reason: reason, fatal: fatal)
        // A report that fails would be uncaught too, and reported again
        .ignore();
  }
}

/// Sends the errors nothing caught to [reporter].
void reportUncaughtErrors(ErrorReporter reporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    // Flutter marks expected failures as silent, such as an emote image that
    // can't load offline
    if (details.silent) return;
    reporter.report(
      details.exception,
      details.stack,
      reason: details.context?.toDescription(),
      fatal: true,
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.report(error, stack, fatal: true);
    return true;
  };
}
