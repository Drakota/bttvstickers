import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/utils/save_with_feedback.dart';
import 'package:bttvstickers/widgets/settings_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PauseAnimationsRow extends StatelessWidget {
  const PauseAnimationsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<Settings>(context);

    void save(bool pause) => saveWithFeedback(
      context,
      save: () => settings.setPauseAnimations(pause),
      failureMessage: "Couldn't save the setting",
    );

    return MergeSemantics(
      child: SettingsRow(
        icon: Icons.pause_circle_outline_rounded,
        title: "Pause animated emotes",
        subtitle: "They still send animated",
        onTap: () => save(!settings.pauseAnimations),
        trailing: Switch(value: settings.pauseAnimations, onChanged: save),
      ),
    );
  }
}
