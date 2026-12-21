import 'package:bttvstickers/services/error_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/memory_error_reporter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MemoryErrorReporter reporter;

  // Installs the handlers only for [body], since the test framework needs its
  // own back to report failures
  void withHandlers(void Function() body) {
    final flutterHandler = FlutterError.onError;
    final platformHandler = PlatformDispatcher.instance.onError;
    final present = FlutterError.presentError;
    FlutterError.presentError = (_) {};
    reporter = MemoryErrorReporter();
    reportUncaughtErrors(reporter);
    try {
      body();
    } finally {
      FlutterError.onError = flutterHandler;
      PlatformDispatcher.instance.onError = platformHandler;
      FlutterError.presentError = present;
    }
  }

  test('Flutter errors are reported as fatal', () {
    final error = StateError('broken');
    withHandlers(
      () => FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          context: ErrorDescription('while testing'),
        ),
      ),
    );
    expect(reporter.reports, [
      (error: error, reason: 'while testing', fatal: true),
    ]);
  });

  test('Silent Flutter errors, like images that fail, are not reported', () {
    withHandlers(
      () => FlutterError.reportError(
        FlutterErrorDetails(exception: StateError('offline'), silent: true),
      ),
    );
    expect(reporter.reports, isEmpty);
  });

  test('Uncaught async errors are reported as fatal and handled', () {
    final error = StateError('broken');
    late bool handled;
    withHandlers(
      () => handled = PlatformDispatcher.instance.onError!(
        error,
        StackTrace.current,
      ),
    );
    expect(handled, isTrue);
    expect(reporter.reports, [(error: error, reason: null, fatal: true)]);
  });
}
