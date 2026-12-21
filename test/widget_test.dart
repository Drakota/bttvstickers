import 'package:bttvstickers/main.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_error_reporter.dart';
import 'fakes/memory_pack_repository.dart';
import 'fakes/memory_settings_repository.dart';

void main() {
  testWidgets('Main page loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ErrorReporter>(create: (context) => MemoryErrorReporter()),
          ChangeNotifierProvider(
            create: (context) => Settings(MemorySettingsRepository()),
          ),
          ChangeNotifierProvider(
            create: (context) => Pack(MemoryPackRepository()),
          ),
        ],
        child: Builder(builder: (_) => const App()),
      ),
    );
  });
}
