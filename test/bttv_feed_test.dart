import 'dart:convert';

import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/services/emotes/bttv_feed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _emote = {'id': 'emote', 'code': 'catJAM', 'imageType': 'gif'};

void main() {
  final cases = <Category, (Object item, String? before)>{
    Category.top: ({'id': 'rank', 'emote': _emote}, 'rank'),
    Category.trending: ({'id': 'rank', 'emote': _emote}, 'rank'),
    Category.shared: (_emote, 'emote'),
  };
  for (final MapEntry(key: category, value: (item, before)) in cases.entries) {
    test('The next page of $category starts after the last one', () async {
      final requests = <Uri>[];
      final feed = BttvFeed(category);
      await http.runWithClient(
        () async {
          expect((await feed.fetchNext()).single.id, 'emote');
          await feed.fetchNext();
        },
        () => MockClient((request) async {
          requests.add(request.url);
          return http.Response(jsonEncode([item]), 200);
        }),
      );
      expect(requests.first.queryParameters, isNot(contains('before')));
      expect(requests.last.queryParameters['before'], before);
    });
  }

  test('Global only has one page', () async {
    final feed = BttvFeed(Category.global);
    await http.runWithClient(
      feed.fetchNext,
      () => MockClient((_) async => http.Response(jsonEncode([_emote]), 200)),
    );
    expect(feed.hasMore, isFalse);
  });
}
