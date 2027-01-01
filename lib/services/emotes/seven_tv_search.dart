import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/services/emotes/emote_search.dart';
import 'package:bttvstickers/services/emotes/seven_tv_api.dart';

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

Future<EmoteSearchPage> searchSevenTv(String query, int page) => fetchSevenTv(
  _searchQuery,
  {'query': query, 'page': page, 'perPage': kItemLimit},
  (data) {
    final search = data['emotes']['search'];
    return (
      emotes: [
        for (final item in search['items'] as List<dynamic>)
          readSevenTvEmote(item, code: item['defaultName'] as String),
      ],
      hasMore: page < (search['pageCount'] as int),
    );
  },
);
