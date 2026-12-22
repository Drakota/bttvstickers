import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> saveWithFeedback(
  BuildContext context, {
  required Future<void> Function() save,
  required String failureMessage,
  String? successMessage,
  EdgeInsets failureMargin = kSaveFailureMargin,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final errorReporter = Provider.of<ErrorReporter>(context, listen: false);

  Future<void> attempt() async {
    messenger.hideCurrentSnackBar();
    try {
      await save();
    } catch (error, stack) {
      errorReporter.report(error, stack, reason: 'while saving');
      messenger.showSnackBar(
        SnackBar(
          content: Text(failureMessage),
          behavior: SnackBarBehavior.floating,
          margin: failureMargin,
          persist: false,
          action: SnackBarAction(label: "Retry", onPressed: attempt),
        ),
      );
      return;
    }
    if (successMessage == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(successMessage),
        duration: kDefaultSnackBarLifetime,
      ),
    );
  }

  return attempt();
}
