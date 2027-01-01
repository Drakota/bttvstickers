import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/services/emotes/emote_pager.dart';
import 'package:bttvstickers/services/emotes/fetch_json.dart';
import 'package:http/http.dart' as http;

/// One of BTTV's own lists: top, trending, newest or global.
class BttvFeed implements EmotePager {
  BttvFeed(this.category);

  final Category category;
  // What the next page starts after
  String? _before;
  bool _hasMore = true;

  @override
  bool get hasMore => _hasMore;

  @override
  Future<List<Emote>> fetchNext() async {
    final uri = Uri.parse(kBttvFeedUrls[category]!)
        .replace(queryParameters: {'limit': '$kItemLimit', 'before': ?_before});
    final items = await fetchJson(
      uri,
      (uri) => http.get(uri, headers: kBttvApiHeaders),
      (json) => (json as List<dynamic>).cast<Map<String, dynamic>>().map((
        item,
      ) {
        // Top and trending wrap the emote, and page by the wrapper's id
        final emote = item['emote'] as Map<String, dynamic>? ?? item;
        return (pageId: item['id'] as String?, emote: Emote.fromJson(emote));
      }).toList(),
    );
    // Global always answers with the whole list
    _hasMore = items.isNotEmpty && category != Category.global;
    if (items.isNotEmpty) _before = items.last.pageId;
    return [for (final item in items) item.emote];
  }
}
