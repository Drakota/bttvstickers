import 'dart:math';

import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/emote_provider.dart';
import 'package:bttvstickers/services/emotes/emote_pager.dart';
import 'package:bttvstickers/services/emotes/seven_tv_search.dart';

typedef EmoteSearchPage = ({List<Emote> emotes, bool hasMore});
typedef ProviderSearch = Future<EmoteSearchPage> Function(
  String query,
  int page,
);

const _defaultSearches = <EmoteProvider, ProviderSearch>{
  EmoteProvider.sevenTv: searchSevenTv,
};

/// Searches several providers at once. One that fails is left out of the page,
/// unless the others found nothing.
class EmoteSearch implements EmotePager {
  EmoteSearch({
    required this.query,
    required this.onProviderFailed,
    this.searches = _defaultSearches,
  }) : _nextPages = {
         if (query.isNotEmpty)
           for (final provider in searches.keys) provider: 1,
       };

  final String query;
  final void Function(Object error, StackTrace stack) onProviderFailed;
  final Map<EmoteProvider, ProviderSearch> searches;
  // Providers leave once they have no more pages
  final Map<EmoteProvider, int> _nextPages;

  @override
  bool get hasMore => _nextPages.isNotEmpty;

  @override
  Future<List<Emote>> fetchNext() async {
    final failures = <(Object, StackTrace)>[];
    final pages = await Future.wait([
      for (final MapEntry(key: provider, value: page) in _nextPages.entries)
        searches[provider]!(query, page).then<EmoteSearchPage?>(
          (result) {
            if (result.hasMore) {
              _nextPages[provider] = page + 1;
            } else {
              _nextPages.remove(provider);
            }
            return result;
          },
          onError: (Object error, StackTrace stack) {
            failures.add((error, stack));
            return null;
          },
        ),
    ]);
    final emotes = _interleave([for (final page in pages) ?page?.emotes]);
    if (emotes.isEmpty && failures.isNotEmpty) {
      final (error, stack) = failures.first;
      Error.throwWithStackTrace(error, stack);
    }
    for (final (error, stack) in failures) {
      onProviderFailed(error, stack);
    }
    return emotes;
  }

  // Each provider sorts by use, but their counts can't be compared
  List<Emote> _interleave(List<List<Emote>> lists) {
    final longest = lists.fold(0, (length, list) => max(length, list.length));
    return [
      for (var i = 0; i < longest; i++)
        for (final list in lists)
          if (i < list.length) list[i],
    ];
  }
}
