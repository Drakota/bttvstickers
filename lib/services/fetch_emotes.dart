import 'dart:convert';
import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:http/http.dart' as http;

/// Safe to report as it is: it never holds the search or the response.
class FetchEmotesException implements Exception {
  const FetchEmotesException(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => 'FetchEmotesException: $message ($path)';
}

Future<List<Emote>> fetchEmotes({
  required Category category,
  String? query,
  String? before,
  int? offset,
  int limit = kItemLimit,
}) async {
  var args = <String, String>{};
  // BTTV can reject an explicit offset of 0, which is the default anyway
  if (offset != null && offset > 0) {
    args["offset"] = offset.toString();
  }
  if (before != null && query == null) {
    args["before"] = before;
  }
  if (query != null) {
    args["query"] = query;
  }
  args["limit"] = limit.toString();

  String url = "";
  String queryString = Uri(queryParameters: args).query;
  switch (category) {
    case Category.top:
      url = kTopEmotesUrl;
      break;
    case Category.trending:
      url = kTrendingEmotesUrl;
      break;
    case Category.shared:
      if (query == null) {
        url = kSharedEmotesUrl;
      } else {
        url = kSharedSearchEmotesUrl;
      }
      break;
    case Category.global:
      url = kGlobalEmotesUrl;
      break;
    default:
      break;
  }

  final uri = Uri.parse("$url?$queryString");
  try {
    final response = await http.get(uri, headers: kEmotesApiHeaders);
    if (response.statusCode != HttpStatus.ok) {
      throw FetchEmotesException(uri.path, 'status ${response.statusCode}');
    }
    final result = jsonDecode(response.body) as List<dynamic>;
    return result.cast<Map<String, dynamic>>().map((item) {
      // Global emotes return the emote directly so if the value in the object's
      // key emote is null we just take the whole object
      final emote = item['emote'] as Map<String, dynamic>?;
      if (emote == null) {
        return Emote.fromJson(item);
      }

      // Offset doesn't work anymore for global emotes so we use the id
      emote['paginationId'] = item['id'];
      return Emote.fromJson(emote);
    }).toList();
  } on SocketException {
    // Also a ClientException when it comes from the http package
    rethrow;
  } on http.ClientException catch (error, stack) {
    Error.throwWithStackTrace(
      FetchEmotesException(uri.path, error.message),
      stack,
    );
  } on FormatException catch (error, stack) {
    Error.throwWithStackTrace(
      FetchEmotesException(uri.path, error.message),
      stack,
    );
  }
}
