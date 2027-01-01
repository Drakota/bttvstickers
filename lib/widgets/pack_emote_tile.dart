import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/widgets/emote_details.dart';
import 'package:bttvstickers/widgets/emote_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PackEmoteTile extends StatelessWidget {
  final Emote emote;
  final bool showProvider;

  const PackEmoteTile({
    super.key,
    required this.emote,
    this.showProvider = false,
  });

  @override
  Widget build(BuildContext context) {
    // Records compare by value, so unchanged tiles skip the rebuild
    return Selector<Pack, ({bool selected, bool added})>(
      selector: (context, pack) => (
        selected: pack.isEmoteSelected(emote),
        added: pack.isEmoteAdded(emote),
      ),
      builder: (context, state, child) => EmoteTile(
        emote: emote,
        selected: state.selected,
        added: state.added,
        showProvider: showProvider,
        onLongPress: () => showEmoteDetails(context, emote),
        onTap: () =>
            Provider.of<Pack>(context, listen: false).toggleSelection(emote),
      ),
    );
  }
}
