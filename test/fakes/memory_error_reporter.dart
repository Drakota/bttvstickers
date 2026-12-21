import 'package:bttvstickers/services/error_reporter.dart';

typedef ErrorReport = ({Object error, String? reason, bool fatal});

/// Keeps the reports in memory, so tests can check what would be sent.
class MemoryErrorReporter implements ErrorReporter {
  final reports = <ErrorReport>[];

  @override
  void report(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) => reports.add((error: error, reason: reason, fatal: fatal));
}
