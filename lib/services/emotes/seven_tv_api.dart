import 'dart:convert';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/emote_provider.dart';
import 'package:bttvstickers/services/emotes/fetch_json.dart';
import 'package:http/http.dart' as http;

/// Asks 7TV's GraphQL API, and reads the `data` of its answer with [parse].
Future<T> fetchSevenTv<T>(
  String query,
  Map<String, Object> variables,
  T Function(dynamic data) parse,
) => fetchJson(
  Uri.parse(kSevenTvApiUrl),
  (uri) => http.post(
    uri,
    headers: const {'Content-Type': 'application/json'},
    body: jsonEncode({'query': query, 'variables': variables}),
  ),
  (json) => parse(json['data']),
);

/// [item] needs its `id` and `flags { animated }`.
Emote readSevenTvEmote(dynamic item, {required String code}) {
  final id = item['id'] as String;
  // GIF for animated emotes, because more apps take it than animated WebP
  final imageType = item['flags']['animated'] as bool ? 'gif' : 'png';
  return Emote(
    id: id,
    code: code,
    imageType: imageType,
    imageUrl: '$kSevenTvCdnUrl/$id/4x.$imageType',
    provider: EmoteProvider.sevenTv,
  );
}
