import 'dart:io';

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/emote_provider.dart';
import 'package:bttvstickers/services/emotes/emote_search.dart';
import 'package:flutter_test/flutter_test.dart';

EmoteSearchPage _page(List<String> codes, {bool hasMore = false}) => (
  emotes: [
    for (final code in codes)
      Emote(id: code, code: code, imageType: 'png', imageUrl: code),
  ],
  hasMore: hasMore,
);

EmoteSearch _search({
  required ProviderSearch first,
  required ProviderSearch second,
  List<Object>? failures,
}) => EmoteSearch(
  query: 'sad',
  onProviderFailed: (error, _) => failures?.add(error),
  searches: {EmoteProvider.sevenTv: first, EmoteProvider.ffz: second},
);

Future<EmoteSearchPage> _offline(String query, int page) async =>
    throw const SocketException('offline');

List<String> _codes(List<Emote> emotes) => [for (final e in emotes) e.code];

void main() {
  test('Results alternate between providers', () async {
    final search = _search(
      first: (_, _) async => _page(['a1', 'a2']),
      second: (_, _) async => _page(['b1']),
    );
    expect(_codes(await search.fetchNext()), ['a1', 'b1', 'a2']);
  });

  test('A provider that is down leaves the results of the others', () async {
    final failures = <Object>[];
    var isDown = true;
    final search = _search(
      first: (query, page) async =>
          isDown ? _offline(query, page) : _page(['a1']),
      second: (_, _) async => _page(['b1']),
      failures: failures,
    );
    expect(_codes(await search.fetchNext()), ['b1']);
    expect(failures.single, isA<SocketException>());

    // It's asked again with the next page
    isDown = false;
    expect(search.hasMore, isTrue);
    expect(_codes(await search.fetchNext()), ['a1']);
    expect(search.hasMore, isFalse);
  });

  test('A failure is thrown when nothing else was found', () async {
    final search = _search(
      first: _offline,
      second: (_, _) async => _page(const []),
    );
    await expectLater(search.fetchNext(), throwsA(isA<SocketException>()));
  });

  test('Only providers with more pages are asked for the next one', () async {
    final firstPages = <int>[];
    final secondPages = <int>[];
    final search = _search(
      first: (_, page) async {
        firstPages.add(page);
        return _page(const [], hasMore: page < 3);
      },
      second: (_, page) async {
        secondPages.add(page);
        return _page(const []);
      },
    );
    while (search.hasMore) {
      await search.fetchNext();
    }
    expect(firstPages, [1, 2, 3]);
    expect(secondPages, [1]);
  });

  test('An empty search asks nobody', () {
    final search = EmoteSearch(query: '', onProviderFailed: (_, _) {});
    expect(search.hasMore, isFalse);
  });
}
