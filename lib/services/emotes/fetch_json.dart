import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:http/http.dart' as http;

/// Safe to report as it is: it never holds the search or the response.
class FetchEmotesException implements Exception {
  const FetchEmotesException(this.url, this.message);

  /// Without its query, which can hold the search.
  final String url;
  final String message;

  @override
  String toString() => 'FetchEmotesException: $message ($url)';
}

/// Sends a request to [uri] and reads its JSON answer with [parse]. Being
/// offline stays a [SocketException], and every other failure becomes a
/// [FetchEmotesException].
Future<T> fetchJson<T>(
  Uri uri,
  Future<http.Response> Function(Uri uri) send,
  T Function(dynamic json) parse,
) async {
  Never fail(String message, StackTrace stack) => Error.throwWithStackTrace(
    FetchEmotesException('${uri.host}${uri.path}', message),
    stack,
  );

  try {
    final response = await send(uri).timeout(kEmotesRequestTimeout);
    if (response.statusCode != HttpStatus.ok) {
      fail('status ${response.statusCode}', StackTrace.current);
    }
    return parse(jsonDecode(response.body));
  } on SocketException {
    // Also a ClientException when it comes from the http package
    rethrow;
  } on http.ClientException catch (error, stack) {
    fail(error.message, stack);
  } on TimeoutException catch (_, stack) {
    fail('timed out', stack);
  } on FormatException catch (error, stack) {
    fail(error.message, stack);
  } on Error catch (error, stack) {
    // The answer doesn't look like what [parse] expects
    fail('unexpected answer, ${error.runtimeType}', stack);
  }
}
