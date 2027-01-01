import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/streamer.dart';
import 'package:bttvstickers/services/emotes/emote_pager.dart';
import 'package:bttvstickers/services/emotes/seven_tv_api.dart';

const _streamersQuery = r'''
query SearchStreamers($query: String!, $perPage: Int!) {
  users {
    search(query: $query, page: 1, perPage: $perPage) {
      items {
        id
        mainConnection { platformDisplayName platformAvatarUrl }
        style { activeEmoteSetId }
        emoteSets { id name kind emotes(page: 1, perPage: 1) { totalCount } }
      }
    }
  }
}''';

const _setQuery = r'''
query EmoteSet($id: Id!, $page: Int!, $perPage: Int!) {
  emoteSets {
    emoteSet(id: $id) {
      emotes(page: $page, perPage: $perPage) {
        pageCount
        items { alias emote { id flags { animated nsfw } } }
      }
    }
  }
}''';

/// Leaves out the people who have no emotes to pick from.
Future<List<Streamer>> searchStreamers(String query) => fetchSevenTv(
  _streamersQuery,
  {'query': query, 'perPage': kStreamerSearchLimit},
  (data) => [
    for (final user in data['users']['search']['items'] as List<dynamic>)
      ?_readStreamer(user),
  ],
);

Streamer? _readStreamer(dynamic user) {
  final connection = user['mainConnection'];
  final activeId = user['style']['activeEmoteSetId'] as String?;
  final sets = [
    for (final set in user['emoteSets'] as List<dynamic>)
      // The other kinds are for the streamer alone, or 7TV's own rewards
      if (set['kind'] == 'NORMAL' && set['emotes']['totalCount'] as int > 0)
        EmoteSet(
          id: set['id'] as String,
          name: set['name'] as String,
          emoteCount: set['emotes']['totalCount'] as int,
        ),
  ];
  if (connection == null || sets.isEmpty) return null;
  return Streamer(
    id: user['id'] as String,
    name: connection['platformDisplayName'] as String,
    avatarUrl: connection['platformAvatarUrl'] as String?,
    sets: [
      ...sets.where((set) => set.id == activeId),
      ...sets.where((set) => set.id != activeId),
    ],
  );
}

/// The emotes of one set, with the names the channel gave them.
class EmoteSetPager implements EmotePager {
  EmoteSetPager(this.setId);

  final String setId;
  int _page = 1;
  bool _hasMore = true;

  @override
  bool get hasMore => _hasMore;

  @override
  Future<List<Emote>> fetchNext() => fetchSevenTv(
    _setQuery,
    {'id': setId, 'page': _page, 'perPage': kEmoteSetPageSize},
    (data) {
      final page = data['emoteSets']['emoteSet']['emotes'];
      final emotes = [
        for (final item in page['items'] as List<dynamic>)
          // Search leaves these out too
          if (!(item['emote']['flags']['nsfw'] as bool))
            readSevenTvEmote(item['emote'], code: item['alias'] as String),
      ];
      // Pages can be short before the last one
      _hasMore = _page < (page['pageCount'] as int);
      _page++;
      return emotes;
    },
  );
}
