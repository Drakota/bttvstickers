import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/screens/packs_screen.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/widgets/pack_button.dart';
import 'package:bttvstickers/widgets/packs/pack_tabs.dart';
import 'package:bttvstickers/widgets/packs/pack_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/memory_error_reporter.dart';
import 'fakes/memory_pack_repository.dart';

Emote _emote(String id) =>
    Emote.fromJson({"id": id, "code": "emote$id", "imageType": "png"});

MemoryPackRepository _repository() => MemoryPackRepository()
  ..packs = [
    SavedPack.first([_emote("1")]),
    const SavedPack(id: "hype", name: "Hype", emotes: []),
    SavedPack(id: "long", name: "W" * kPackNameMaxLength, emotes: const []),
  ];

Future<Pack> _pump(
  WidgetTester tester,
  MemoryPackRepository repository,
  Widget child, {
  Size size = const Size(360, 640),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final pack = Pack(repository);
  await pack.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ErrorReporter>.value(value: MemoryErrorReporter()),
        ChangeNotifierProvider.value(value: pack),
      ],
      child: MaterialApp(home: child),
    ),
  );
  await tester.pumpAndSettle();
  return pack;
}

List<String> _names(MemoryPackRepository repository) => [
  for (final pack in repository.packs) pack.name,
];

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _button(String pack, String tooltip) => find.descendant(
  of: find.widgetWithText(PackTile, pack),
  matching: find.byTooltip(tooltip),
);

void main() {
  for (final size in [const Size(360, 640), const Size(800, 360)]) {
    testWidgets('A pack can be renamed at $size', (tester) async {
      final repository = _repository();
      await _pump(tester, repository, const PacksScreen(), size: size);
      await _tap(tester, _button("Hype", "Rename"));

      await tester.enterText(find.byType(TextField), "  ");
      await _tap(tester, find.text("Rename"));
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.enterText(find.byType(TextField), " Sad ");
      await tester.pump();
      await _tap(tester, find.text("Rename"));
      expect(_names(repository)[1], "Sad");
      expect(find.text("Sad"), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('A pack is only deleted once confirmed', (tester) async {
    final repository = _repository();
    await _pump(tester, repository, const PacksScreen());
    await _tap(tester, _button("Hype", "Delete"));
    await _tap(tester, find.text("Cancel"));
    expect(repository.packs, hasLength(3));

    await _tap(tester, _button("Hype", "Delete"));
    await _tap(tester, find.text("Delete"));
    expect(_names(repository), isNot(contains("Hype")));
    expect(find.text("Hype"), findsNothing);
  });

  testWidgets('The only pack cannot be deleted', (tester) async {
    await _pump(tester, MemoryPackRepository(), const PacksScreen());
    await _tap(tester, find.byTooltip("Delete"));
    expect(find.byType(AlertDialog), findsNothing);
  });

  for (final fails in [false, true]) {
    testWidgets('Dragging moves a pack, failed save: $fails', (tester) async {
      final repository = _repository()..failSaves = fails;
      final before = _names(repository);
      await _pump(tester, repository, const PacksScreen());
      final drag = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.drag_handle).first),
      );
      await tester.pump(const Duration(milliseconds: 200));
      for (var i = 0; i < 4; i++) {
        await drag.moveBy(const Offset(0, 25));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await drag.up();
      await tester.pumpAndSettle();

      final expected = fails ? before : [before[1], before[0], before[2]];
      expect(_names(repository), expected);
      final shown = tester.widgetList<PackTile>(find.byType(PackTile));
      expect([for (final tile in shown) tile.pack.name], expected);
      expect(
        find.text("Couldn't move Your pack"),
        fails ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('Tabs switch packs and create new ones', (tester) async {
    final repository = _repository();
    final pack = await _pump(
      tester,
      repository,
      const Scaffold(body: PackTabs()),
    );
    await _tap(tester, find.text("Hype"));
    expect(pack.open.id, "hype");

    await tester.ensureVisible(find.text("+ New pack"));
    await tester.pumpAndSettle();
    await _tap(tester, find.text("+ New pack"));
    await tester.enterText(find.byType(TextField), "Sad");
    await tester.pump();
    await _tap(tester, find.text("Create"));
    expect(_names(repository).last, "Sad");
    expect(pack.open.name, "Sad");
    // Scrolled to, past the long one
    expect(find.text("Sad").hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Picked emotes can be saved to any pack', (tester) async {
    final repository = _repository();
    final pack = await _pump(
      tester,
      repository,
      const Scaffold(body: PackButton()),
    );
    pack.openPack("long");
    pack.toggleSelection(_emote("2"));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await _tap(tester, find.byTooltip("Save to another pack"));
    await _tap(tester, find.text("Hype"));
    expect(repository.packs[1].emotes.single.id, "2");
    expect(find.byType(FilledButton), findsNothing);

    pack.toggleSelection(_emote("3"));
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip("Save to another pack"));
    await _tap(tester, find.text("New pack"));
    await tester.enterText(find.byType(TextField), "Sad");
    await tester.pump();
    await _tap(tester, find.text("Create"));
    expect(repository.packs.last.name, "Sad");
    expect(repository.packs.last.emotes.single.id, "3");
  });

  testWidgets('With one pack, there is no other to save to', (tester) async {
    final pack = await _pump(
      tester,
      MemoryPackRepository(),
      const Scaffold(body: PackButton()),
    );
    pack.toggleSelection(_emote("1"));
    await tester.pumpAndSettle();
    expect(find.text("Save pack · 1 sticker"), findsOneWidget);
    expect(find.byTooltip("Save to another pack"), findsNothing);
  });
}
