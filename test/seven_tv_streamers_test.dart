import 'dart:convert';

import 'package:bttvstickers/services/emotes/seven_tv_streamers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes/provider_answers.dart';

void main() {
  test('Streamers list their channel sets, starting with the active one', () {
    return http.runWithClient(
      () async {
        final streamer = (await searchStreamers('xqc')).single;
        expect(streamer.name, 'xQc');
        expect(streamer.sets.map((set) => set.id), ['active', 'other']);
      },
      () => MockClient(
        (_) async => streamersAnswer([
          sevenTvUser(
            name: 'xQc',
            activeSetId: 'active',
            sets: [
              (id: 'other', name: 'Halloween', kind: 'NORMAL', count: 9),
              (id: 'personal', name: 'Personal', kind: 'PERSONAL', count: 3),
              (id: 'active', name: 'Emotes', kind: 'NORMAL', count: 973),
              (id: 'special', name: 'NNYS 2024', kind: 'SPECIAL', count: 5),
              (id: 'empty', name: 'Empty', kind: 'NORMAL', count: 0),
            ],
          ),
          sevenTvUser(name: 'xQcPilot'),
        ]),
      ),
    );
  });

  test("A set's emotes keep the channel's names, without unsafe ones", () {
    return http.runWithClient(
      () async {
        final emotes = await EmoteSetPager('set').fetchNext();
        expect(emotes.single.code, 'Happi');
        expect(emotes.single.imageUrl, 'https://cdn.7tv.app/emote/a/4x.png');
      },
      () => MockClient(
        (_) async => emoteSetAnswer([
          (id: 'a', alias: 'Happi', nsfw: false),
          (id: 'b', alias: 'unsafe', nsfw: true),
        ]),
      ),
    );
  });

  test('A set is read to its last page, asking for a failed one again', () {
    final pages = <int>[];
    var failing = false;
    return http.runWithClient(
      () async {
        final pager = EmoteSetPager('set');
        await pager.fetchNext();
        failing = true;
        await expectLater(pager.fetchNext(), throwsException);
        failing = false;
        expect(pager.hasMore, isTrue);
        await pager.fetchNext();
        expect(pager.hasMore, isFalse);
        expect(pages, [1, 2, 2]);
      },
      () => MockClient((request) async {
        pages.add(jsonDecode(request.body)['variables']['page'] as int);
        return failing
            ? http.Response('', 500)
            // Pages can be empty before the last one
            : emoteSetAnswer(const [], pageCount: 2);
      }),
    );
  });
}
