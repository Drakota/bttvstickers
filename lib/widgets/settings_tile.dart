import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSubheader extends StatelessWidget {
  final String text;

  const SettingsSubheader(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: kSettingsSubheaderInset,
        bottom: kSettingsSubheaderSpacing,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: kSettingsSubheaderTextSize,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const SettingsGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: settingsControlColorOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(kSettingsGroupBorderRadius),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1.0,
                thickness: 1.0,
                indent: kSettingsRowTextInset,
                color: colorScheme.outline.withValues(
                  alpha: kSettingsGroupDividerOpacity,
                ),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final void Function()? onTap;

  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: kSettingsSpacing,
          vertical: kSettingsRowVerticalPadding,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: kSettingsRowIconSize,
              color: colorScheme.onSurface,
            ),
            const SizedBox(
              width:
                  kSettingsRowTextInset -
                  kSettingsSpacing -
                  kSettingsRowIconSize,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: kSettingsTextSize,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: kSettingsSubtitleTextSize,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right_rounded, color: colorScheme.outline),
          ],
        ),
      ),
    );
  }
}

Color settingsControlColorOf(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    colorScheme.surfaceContainer.withValues(alpha: kSettingsControlOpacity),
    colorScheme.surface,
  );
}
