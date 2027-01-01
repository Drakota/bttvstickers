import 'dart:convert';

import 'package:http/http.dart' as http;

// What 7TV answers, with only the fields the app reads

http.Response sevenTvAnswer(
  List<({String id, String name, bool animated})> emotes, {
  int pageCount = 1,
}) => _json({
  'data': {
    'emotes': {
      'search': {
        'pageCount': pageCount,
        'items': [
          for (final emote in emotes)
            {
              'id': emote.id,
              'defaultName': emote.name,
              'flags': {'animated': emote.animated},
            },
        ],
      },
    },
  },
});

/// A user of 7TV, as its search answers them.
Map<String, Object?> sevenTvUser({
  required String name,
  String? activeSetId,
  List<({String id, String name, String kind, int count})> sets = const [],
}) => {
  'id': name,
  'mainConnection': {'platformDisplayName': name, 'platformAvatarUrl': null},
  'style': {'activeEmoteSetId': activeSetId},
  'emoteSets': [
    for (final set in sets)
      {
        'id': set.id,
        'name': set.name,
        'kind': set.kind,
        'emotes': {'totalCount': set.count},
      },
  ],
};

http.Response streamersAnswer(List<Map<String, Object?>> users) => _json({
  'data': {
    'users': {
      'search': {'items': users},
    },
  },
});

http.Response emoteSetAnswer(
  List<({String id, String alias, bool nsfw})> emotes, {
  int pageCount = 1,
}) => _json({
  'data': {
    'emoteSets': {
      'emoteSet': {
        'emotes': {
          'pageCount': pageCount,
          'items': [
            for (final emote in emotes)
              {
                'alias': emote.alias,
                'emote': {
                  'id': emote.id,
                  'flags': {'animated': false, 'nsfw': emote.nsfw},
                },
              },
          ],
        },
      },
    },
  },
});

http.Response _json(Object body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json'},
);
