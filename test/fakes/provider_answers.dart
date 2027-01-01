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

http.Response _json(Object body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json'},
);
