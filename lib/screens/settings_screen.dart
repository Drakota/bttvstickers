import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/screens/setup_screen.dart';
import 'package:bttvstickers/widgets/clear_pack_tile.dart';
import 'package:bttvstickers/widgets/pause_animations_row.dart';
import 'package:bttvstickers/widgets/settings_header.dart';
import 'package:bttvstickers/widgets/settings_tile.dart';
import 'package:bttvstickers/widgets/theme_selector.dart';
import 'package:bttvstickers/widgets/version_footer.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = "/settings";

  const SettingsScreen({super.key});

  // Not opaque: the home screen stays visible while this page animates its
  // own header and card in
  static Route<void> route() => PageRouteBuilder(
    settings: const RouteSettings(name: routeName),
    opaque: false,
    transitionDuration: kOverlayRouteTime,
    reverseTransitionDuration: kOverlayRouteTime,
    pageBuilder: (context, animation, secondaryAnimation) =>
        const SettingsScreen(),
  );

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  CurvedAnimation? _animation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The route isn't available in initState, and keeps the same animation
    _animation ??= CurvedAnimation(
      parent:
          ModalRoute.of(context)?.animation ??
          const AlwaysStoppedAnimation(1.0),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _animation?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animation = _animation!;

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

  Future<void> _openStoreListing(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    bool opened;
    try {
      opened = await launchUrl(
        Uri.parse(kStoreListingUrl),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      opened = false;
    }
    if (opened) return;
    messenger.showSnackBar(
      const SnackBar(content: Text("Couldn't open the Play Store")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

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
                  const SettingsSubheader("Emotes"),
                  const SettingsGroup(children: [PauseAnimationsRow()]),
                  const SizedBox(height: kSettingsSectionSpacing),
                  const SettingsSubheader("Help"),
                  SettingsGroup(
                    children: [
                      SettingsRow(
                        icon: Icons.keyboard_outlined,
                        title: "Set up the keyboard",
                        onTap: () =>
                            Navigator.push(context, SetupScreen.route()),
                      ),
                      SettingsRow(
                        icon: Icons.star_outline_rounded,
                        title: "Rate the app",
                        onTap: () => _openStoreListing(context),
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
