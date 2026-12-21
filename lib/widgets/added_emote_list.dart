import 'dart:math';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/widgets/emote_tile.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class AddedEmoteList extends StatefulWidget {
  const AddedEmoteList({Key? key}) : super(key: key);

  @override
  _AddedEmoteListState createState() => _AddedEmoteListState();
}

class _AddedEmoteListState extends State<AddedEmoteList> {
  final Map<String, Emote> _addedEmotes = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pack = Provider.of<Pack>(context);
    // Unselected emotes stay listed while editing, so they can be picked again
    if (!pack.isEditing) _addedEmotes.clear();
    // Tapping a saved emote moves the rest of the pack to the selection
    // until it's saved again, so show both
    for (final emote in [...pack.added, ...pack.selected]) {
      _addedEmotes[emote.id] = emote;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pack = Provider.of<Pack>(context);
    if (_addedEmotes.isEmpty) return const _EmptyPack();
    final emotes = _addedEmotes.values.toList();

    return OrientationBuilder(
      builder: (context, orientation) => CustomScrollView(
        slivers: sheetSlivers(context, [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              kDefaultPadding,
              0.0,
              kDefaultPadding,
              kFloatingBarClearance,
            ),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: orientation == Orientation.portrait
                    ? kEmoteListVerticalItemCount
                    : kEmoteListHorizontalItemCount,
                crossAxisSpacing: kEmoteListSpacing,
                mainAxisSpacing: kEmoteListSpacing,
              ),
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) => EmoteTile(
                  emote: emotes[index],
                  selected: pack.isEmoteSelected(emotes[index]),
                  added: pack.isEmoteAdded(emotes[index]),
                  onTap: () => pack.toggleSelection(emotes[index]),
                ),
                childCount: emotes.length,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _EmptyPack extends StatelessWidget {
  const _EmptyPack();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final imageWidth = min(
      kEmptyPackImageWidth,
      MediaQuery.of(context).size.height * kEmptyPackImageHeightFactor,
    );

    return SheetCard(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          kDefaultPadding * 3,
          0.0,
          kDefaultPadding * 3,
          kFloatingBarInset + MediaQuery.of(context).padding.bottom,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                "assets/icons/sadge_silhouette.svg",
                width: imageWidth,
                height: imageWidth,
                colorFilter: ColorFilter.mode(
                  colorScheme.onSurface.withValues(
                    alpha: kEmptyPackImageOpacity,
                  ),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(height: kDefaultPadding * 2),
              Text(
                "Seems empty here…",
                style: TextStyle(
                  fontSize: kEmptyPackTitleSize,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface.withValues(
                    alpha: kEmptyPackTitleOpacity,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: kDefaultPadding),
              Text(
                "Tap emotes in Top, Trending, New or Global, then save them "
                "to your pack.",
                style: textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurface.withValues(
                    alpha: kEmptyPackHintOpacity,
                  ),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
