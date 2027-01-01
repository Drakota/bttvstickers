import 'dart:convert';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/emote_provider.dart';
import 'package:bttvstickers/services/emotes/emote_search.dart';
import 'package:bttvstickers/services/emotes/fetch_json.dart';
import 'package:http/http.dart' as http;

const _searchQuery = r'''
query SearchEmotes($query: String!, $page: Int!, $perPage: Int!) {
  emotes {
    search(
      query: $query
      page: $page
      perPage: $perPage
      sort: { sortBy: TOP_ALL_TIME, order: DESCENDING }
      filters: { nsfw: false }
    ) {
      pageCount
      items { id defaultName flags { animated } }
    }
  }
}''';

Future<EmoteSearchPage> searchSevenTv(String query, int page) => fetchJson(
  Uri.parse(kSevenTvApiUrl),
  (uri) => http.post(
    uri,
    headers: const {'Content-Type': 'application/json'},
    body: jsonEncode({
      'query': _searchQuery,
      'variables': {'query': query, 'page': page, 'perPage': kItemLimit},
    }),
  ),
  (json) {
    final search = json['data']['emotes']['search'];
    return (
      emotes: [
        for (final item in search['items'] as List<dynamic>) _emote(item),
      ],
      hasMore: page < (search['pageCount'] as int),
    );
  },
);

Emote _emote(dynamic item) {
  final id = item['id'] as String;
  // GIF for animated emotes, because more apps take it than animated WebP
  final imageType = item['flags']['animated'] as bool ? 'gif' : 'png';
  return Emote(
    id: id,
    code: item['defaultName'] as String,
    imageType: imageType,
    imageUrl: '$kSevenTvCdnUrl/$id/4x.$imageType',
    provider: EmoteProvider.sevenTv,
  );
}
