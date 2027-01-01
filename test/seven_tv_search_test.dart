import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/models/emote_provider.dart';
import 'package:bttvstickers/services/emotes/emote_search.dart';
import 'package:bttvstickers/services/emotes/fetch_json.dart';
import 'package:bttvstickers/services/emotes/seven_tv_search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fakes/provider_answers.dart';

const _query = 'private search';

Future<EmoteSearchPage> _searchWith(
  MockClientHandler handler, {
  int page = 1,
}) => http.runWithClient(
  () => searchSevenTv(_query, page),
  () => MockClient(handler),
);

Future<Object> _errorOf(MockClientHandler handler) async {
  try {
    await _searchWith(handler);
  } catch (error) {
    return error;
  }
  fail('The request should have failed');
}

void main() {
  final failures = <String, (MockClientHandler, String)>{
    'an error status': (
      (_) async => http.Response('secret body', 401),
      'status 401',
    ),
    'a response that is not JSON': (
      (_) async => http.Response('secret body', 200),
      'Unexpected character',
    ),
    // 7TV answers its errors with a 200
    'a response without emotes': (
      (_) async => http.Response('{"data":null,"errors":["secret"]}', 200),
      'unexpected answer',
    ),
    'a dropped connection': (
      (request) async =>
          throw http.ClientException('Connection closed', request.url),
      'Connection closed',
    ),
  };
  for (final MapEntry(key: name, value: (handler, message))
      in failures.entries) {
    test('$name leaves the search and the response out of the error', () async {
      final error = await _errorOf(handler);
      expect(error, isA<FetchEmotesException>());
      expect('$error', contains(message));
      expect('$error', contains('7tv.io/v4/gql'));
      expect('$error', isNot(contains('private')));
      expect('$error', isNot(contains('secret')));
    });
  }

  test('Being offline stays a SocketException', () async {
    final error = await _errorOf(
      (_) async => throw const SocketException('offline'),
    );
    expect(error, isA<SocketException>());
  });

  testWidgets('A request that is never answered is given up on', (
    tester,
  ) async {
    Object? error;
    unawaited(
      _errorOf((_) => Completer<http.Response>().future)
          .then((result) => error = result),
    );
    await tester.pump(const Duration(seconds: 11));
    expect('$error', contains('timed out'));
  });

  test('Asks for a page of emotes that are safe for everyone', () async {
    final page = await _searchWith((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['query'], contains('nsfw: false'));
      expect(body['variables'], containsPair('query', _query));
      expect(body['variables'], containsPair('page', 2));
      return sevenTvAnswer(const [], pageCount: 3);
    }, page: 2);
    expect(page.hasMore, isTrue);
  });

  test('The last page has no more after it', () async {
    final page = await _searchWith(
      (_) async => sevenTvAnswer(const [], pageCount: 2),
      page: 2,
    );
    expect(page.hasMore, isFalse);
  });

  test('Emotes link to an image that can be sent', () async {
    final page = await _searchWith(
      (_) async => sevenTvAnswer([
        (id: 'a', name: 'catJAM', animated: true),
        (id: 'b', name: 'Sadge', animated: false),
      ]),
    );
    final [animated, still] = page.emotes;
    expect(animated.provider, EmoteProvider.sevenTv);
    expect(animated.code, 'catJAM');
    expect(animated.imageType, 'gif');
    expect(animated.imageUrl, 'https://cdn.7tv.app/emote/a/4x.gif');
    expect(still.imageType, 'png');
    expect(still.imageUrl, 'https://cdn.7tv.app/emote/b/4x.png');
  });
}
