import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/screens/home_screen.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/services/pack_repository.dart';
import 'package:bttvstickers/services/settings_repository.dart';
import 'package:bttvstickers/themes/dark_theme.dart';
import 'package:bttvstickers/themes/light_theme.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final errorReporter = CrashlyticsErrorReporter();
  reportUncaughtErrors(errorReporter);

  final settings = Settings(FileSettingsRepository());
  final pack = Pack(FilePackRepository());
  // Loaded before the first frame, so the theme and pack don't change on screen
  await Future.wait<void>([
    // Crashes while developing would count as users' crashes
    FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode),
    _loadOrReport(settings.load(), errorReporter),
    _loadOrReport(pack.load(), errorReporter),
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(
    MultiProvider(
      providers: [
        Provider<ErrorReporter>.value(value: errorReporter),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: pack),
      ],
      child: const App(),
    ),
  );
}

// Saved data that can't be read leaves the defaults, rather than keeping the
// app from opening
Future<void> _loadOrReport(Future<void> load, ErrorReporter reporter) async {
  try {
    await load;
  } catch (exception, stack) {
    reporter.report(exception, stack, reason: 'while loading saved data');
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
      home: const HomeScreen(),
      navigatorObservers: [
        // Firebase isn't initialized in widget tests
        if (Firebase.apps.isNotEmpty)
          FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
    );
  }
}
