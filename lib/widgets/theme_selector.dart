import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/utils/save_with_feedback.dart';
import 'package:bttvstickers/widgets/settings_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<Settings>(context);
    final colorScheme = Theme.of(context).colorScheme;
    final controlColor = settingsControlColorOf(context);

    return SegmentedButton<ThemeMode>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: controlColor,
        foregroundColor: colorScheme.onSurface,
        selectedBackgroundColor: Color.alphaBlend(
          colorScheme.secondary.withValues(
            alpha: kSettingsControlSelectedOpacity,
          ),
          controlColor,
        ),
        // The light accent is too pale for text on a light theme
        selectedForegroundColor: colorScheme.brightness == Brightness.dark
            ? colorScheme.secondary
            : colorScheme.onSurface,
        side: BorderSide(
          color: colorScheme.outline.withValues(
            alpha: kSettingsControlBorderOpacity,
          ),
        ),
        minimumSize: const Size.fromHeight(kSettingsControlHeight),
        iconSize: kSettingsControlIconSize,
        textStyle: const TextStyle(
          fontSize: kSettingsTextSize,
          fontWeight: FontWeight.w500,
        ),
      ),
      segments: const [
        ButtonSegment(
          value: ThemeMode.light,
          icon: Icon(Icons.light_mode_outlined),
          label: Text("Light"),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          icon: Icon(Icons.dark_mode_outlined),
          label: Text("Dark"),
        ),
        ButtonSegment(
          value: ThemeMode.system,
          icon: Icon(Icons.brightness_auto_outlined),
          label: Text("System"),
        ),
      ],
      selected: {settings.theme},
      onSelectionChanged: (value) => saveWithFeedback(
        context,
        save: () => settings.setTheme(value.first),
        failureMessage: "Couldn't save the theme",
      ),
    );
  }
}
