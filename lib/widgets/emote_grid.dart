import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/widgets/pack_emote_tile.dart';
import 'package:material_ui/material_ui.dart';

class EmoteGrid extends StatelessWidget {
  final List<Emote> emotes;
  final double bottomPadding;

  const EmoteGrid({
    super.key,
    required this.emotes,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        kDefaultPadding,
        0.0,
        kDefaultPadding,
        bottomPadding,
      ),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: kEmoteTileMaxWidth,
          crossAxisSpacing: kEmoteListSpacing,
          mainAxisSpacing: kEmoteListSpacing,
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) =>
              PackEmoteTile(emote: emotes[index]),
          childCount: emotes.length,
        ),
      ),
    );
  }
}
