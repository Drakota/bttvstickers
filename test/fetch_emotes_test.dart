import 'dart:io';

import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/services/fetch_emotes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _query = 'private search';

Future<Object> _errorOf(MockClientHandler handler) async {
  try {
    await http.runWithClient(
      () => fetchEmotes(category: Category.shared, query: _query),
      () => MockClient(handler),
    );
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
      expect('$error', contains('/3/emotes/shared/search'));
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
}
