import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/utils/save_with_feedback.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Saves the picked emotes to [target] and opens it. For the home screen, where
/// the message has to clear the floating bar.
Future<void> saveToPack(BuildContext context, SavedPack target) {
  final pack = Provider.of<Pack>(context, listen: false);
  return saveWithFeedback(
    context,
    save: () => pack.saveTo(target),
    failureMessage: "Couldn't save ${target.name}",
    failureMargin: kPackSaveFailureMargin,
  );
}
