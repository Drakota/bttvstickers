import 'package:bttvstickers/extensions/first_where_or_null.dart';

/// The site an emote comes from.
enum EmoteProvider {
  bttv('bttv'),
  sevenTv('7tv'),
  ffz('ffz');

  const EmoteProvider(this.savedName);

  /// Written in people's saved packs, so it can't change.
  final String savedName;

  static EmoteProvider? fromSavedName(String name) =>
      values.firstWhereOrNull((provider) => provider.savedName == name);
}
