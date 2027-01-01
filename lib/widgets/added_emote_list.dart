import 'dart:math';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/widgets/emote_grid.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:bttvstickers/widgets/packs/pack_tabs.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class AddedEmoteList extends StatefulWidget {
  const AddedEmoteList({super.key});

  @override
  State<AddedEmoteList> createState() => _AddedEmoteListState();
}

class _AddedEmoteListState extends State<AddedEmoteList> {
  late final Pack _pack;
  Map<EmoteKey, Emote> _addedEmotes = {};
  late String _openId;

  @override
  void initState() {
    super.initState();
    _pack = Provider.of<Pack>(context, listen: false);
    _openId = _pack.open.id;
    _addedEmotes = _listedEmotes();
    _pack.addListener(_onPackChanged);
  }

  @override
  void dispose() {
    _pack.removeListener(_onPackChanged);
    super.dispose();
  }

  // Tiles follow the selection themselves, so the grid only rebuilds when the
  // emotes it lists change
  void _onPackChanged() {
    final emotes = _listedEmotes();
    _openId = _pack.open.id;
    if (listEquals([...emotes.keys], [..._addedEmotes.keys])) return;
    setState(() => _addedEmotes = emotes);
  }

  Map<EmoteKey, Emote> _listedEmotes() => {
    // Unselected emotes stay listed while editing, so they can be picked again
    if (_pack.isEditing && _pack.open.id == _openId) ..._addedEmotes,
    // Tapping a saved emote moves the rest of the pack to the selection
    // until it's saved again, so show both
    for (final emote in [..._pack.added, ..._pack.selected]) emote.key: emote,
  };

  @override
  Widget build(BuildContext context) {
    if (_addedEmotes.isEmpty) {
      return const SheetCard(
        child: Column(
          children: [
            PackTabs(),
            Expanded(child: _EmptyPack()),
          ],
        ),
      );
    }
    final emotes = _addedEmotes.values.toList();

    return CustomScrollView(
      slivers: sheetSlivers(context, [
        const SliverToBoxAdapter(child: PackTabs()),
        const SliverToBoxAdapter(child: SizedBox(height: kDefaultPadding)),
        EmoteGrid(emotes: emotes, bottomPadding: kFloatingBarClearance),
      ]),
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
      MediaQuery.sizeOf(context).height * kEmptyPackImageHeightFactor,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        kDefaultPadding * 3,
        0.0,
        kDefaultPadding * 3,
        kFloatingBarInset + MediaQuery.paddingOf(context).bottom,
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
                colorScheme.onSurface.withValues(alpha: kEmptyPackImageOpacity),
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
    );
  }
}
