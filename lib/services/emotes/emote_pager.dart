import 'package:bttvstickers/models/emote.dart';

/// Goes through a list of emotes one page at a time.
abstract interface class EmotePager {
  bool get hasMore;

  /// A failed page is fetched again by the next call.
  Future<List<Emote>> fetchNext();
}
