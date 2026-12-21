import 'package:bttvstickers/screens/home_screen.dart';
import 'package:bttvstickers/screens/settings_screen.dart';
import 'package:bttvstickers/screens/tutorial_screen.dart';
import 'package:material_ui/material_ui.dart';

class Route {
  WidgetBuilder builder;
  TransitionSettings? transitionSettings;
  // Drawn over the previous page, which stays visible while the new page
  // animates its own parts in
  bool overlay;

  Route({
    required this.builder,
    this.transitionSettings,
    this.overlay = false,
  });
}

class TransitionSettings {
  Offset startPosition;

  TransitionSettings({required this.startPosition});
}

final Map<String, Route> routes = {
  HomeScreen.routeName: Route(
    builder: (context) => const HomeScreen(),
  ),
  SettingsScreen.routeName: Route(
    builder: (context) => const SettingsScreen(),
    overlay: true,
  ),
  TutorialScreen.routeName: Route(
    builder: (context) => const TutorialScreen(),
  ),
};
