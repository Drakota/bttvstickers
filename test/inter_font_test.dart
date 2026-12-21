import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Every weight the theme and widgets ask Inter for
const _usedWeights = [
  FontWeight.w300,
  FontWeight.w400,
  FontWeight.w500,
  FontWeight.w600,
  FontWeight.w700,
  FontWeight.w900,
];

double _textWidth(FontWeight weight) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'Hamburgefonstiv',
      style: TextStyle(fontFamily: 'Inter', fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/InterVariable.ttf'));
    await loader.load();
  });

  // A single variable file only has real weights if the engine maps
  // fontWeight onto its wght axis; a faked bold keeps the same advances
  test('Inter gets wider with each weight the app uses', () {
    final widths = _usedWeights.map(_textWidth).toList();
    for (var i = 1; i < widths.length; i++) {
      expect(
        widths[i],
        greaterThan(widths[i - 1]),
        reason:
            '${_usedWeights[i]} should be wider than ${_usedWeights[i - 1]}',
      );
    }
  });
}
