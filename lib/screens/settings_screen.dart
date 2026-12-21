import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/screens/tutorial_screen.dart';
import 'package:bttvstickers/widgets/clear_pack_tile.dart';
import 'package:bttvstickers/widgets/settings_header.dart';
import 'package:bttvstickers/widgets/settings_tile.dart';
import 'package:bttvstickers/widgets/theme_selector.dart';
import 'package:bttvstickers/widgets/version_footer.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  static String routeName = "/settings";

  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent:
          ModalRoute.of(context)?.animation ??
          const AlwaysStoppedAnimation(1.0),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          SettingsHeader(animation: animation),
          Expanded(
            // The home screen's header stays put, only the card slides in
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0.0, 1.0),
                end: Offset.zero,
              ).animate(animation),
              child: const _SettingsCard(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(kLayerRadius),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            kSettingsSpacing,
            kSettingsSpacing,
            kSettingsSpacing,
            kSettingsSpacing + bottomInset,
          ),
          child: ConstrainedBox(
            // Fill the card so the version can sit at the bottom
            constraints: BoxConstraints(
              minHeight:
                  constraints.maxHeight - kSettingsSpacing * 2 - bottomInset,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SettingsSubheader("Theme"),
                  const ThemeSelector(),
                  const SizedBox(height: kSettingsSectionSpacing),
                  const SettingsSubheader("Help"),
                  SettingsGroup(
                    children: [
                      SettingsRow(
                        icon: Icons.help_outline,
                        title: "Tutorial",
                        onTap: () => Navigator.pushNamed(
                          context,
                          TutorialScreen.routeName,
                        ),
                      ),
                      SettingsRow(
                        icon: Icons.star_outline_rounded,
                        title: "Rate the app",
                        onTap: () => InAppReview.instance.openStoreListing(),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const SizedBox(height: kSettingsSectionSpacing),
                  const ClearPackTile(),
                  const SizedBox(height: kSettingsSpacing),
                  const VersionFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
