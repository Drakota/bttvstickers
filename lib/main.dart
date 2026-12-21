import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/routes.dart';
import 'package:bttvstickers/screens/home_screen.dart';
import 'package:bttvstickers/services/pack_repository.dart';
import 'package:bttvstickers/services/settings_repository.dart';
import 'package:bttvstickers/themes/dark_theme.dart';
import 'package:bttvstickers/themes/light_theme.dart';
import 'package:bttvstickers/utils/create_route.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = Settings(FileSettingsRepository());
  final pack = Pack(FilePackRepository());
  // Loaded before the first frame, so the theme and pack don't change on screen
  await Future.wait<void>([
    Firebase.initializeApp(),
    _loadOrReport(settings.load()),
    _loadOrReport(pack.load()),
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: pack),
      ],
      child: const App(),
    ),
  );
}

// Saved data that can't be read leaves the defaults, rather than keeping the
// app from opening
Future<void> _loadOrReport(Future<void> load) async {
  try {
    await load;
  } catch (exception, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: exception,
        stack: stack,
        context: ErrorDescription('while loading saved data'),
      ),
    );
  }
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<Settings>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: kAppTitle,
      themeMode: settings.theme,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      initialRoute: HomeScreen.routeName,
      onGenerateRoute: (settings) {
        var route = routes[settings.name];
        if (route == null) {
          throw Exception("Route is not defined in routes file...");
        }
        return createRoute(route);
      },
      navigatorObservers: [
        // Firebase isn't initialized in widget tests
        if (Firebase.apps.isNotEmpty)
          FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
    );
  }
}
