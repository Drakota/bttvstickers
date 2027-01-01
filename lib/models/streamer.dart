/// A channel whose emotes can be picked from.
class Streamer {
  const Streamer({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.sets,
  });

  final String id;
  final String name;
  final String? avatarUrl;

  /// Never empty. The set that's active on the channel comes first.
  final List<EmoteSet> sets;
}

/// A named group of emotes. A channel uses one at a time.
class EmoteSet {
  const EmoteSet({
    required this.id,
    required this.name,
    required this.emoteCount,
  });

  final String id;
  final String name;
  final int emoteCount;
}
