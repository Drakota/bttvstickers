import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/streamer.dart';
import 'package:bttvstickers/services/emotes/seven_tv_streamers.dart';
import 'package:bttvstickers/widgets/floating_page.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:bttvstickers/widgets/network_emote_list.dart';
import 'package:bttvstickers/widgets/streamers/emote_set_bar.dart';
import 'package:bttvstickers/widgets/streamers/streamer_avatar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Where emotes are picked from a streamer's sets.
class StreamerScreen extends StatefulWidget {
  static const routeName = "/streamer";

  final Streamer streamer;

  const StreamerScreen({super.key, required this.streamer});

  static Route<void> route(Streamer streamer) => MaterialPageRoute(
    settings: const RouteSettings(name: routeName),
    builder: (context) => StreamerScreen(streamer: streamer),
  );

  @override
  State<StreamerScreen> createState() => _StreamerScreenState();
}

class _StreamerScreenState extends State<StreamerScreen> {
  late EmoteSet _open = widget.streamer.sets.first;
  // The first page of the open set
  List<Emote> _firstPage = const [];

  @override
  Widget build(BuildContext context) {
    final canSelectAll =
        _firstPage.isNotEmpty && _open.emoteCount <= kSelectAllLimit;

    return FloatingPage(
      bar: EmoteSetBar(
        sets: widget.streamer.sets,
        open: _open,
        onOpened: (set) => setState(() {
          if (set == _open) return;
          _open = set;
          _firstPage = const [];
        }),
        onSelectAll: canSelectAll
            ? () => Provider.of<Pack>(
                context,
                listen: false,
              ).selectAll(_firstPage)
            : null,
      ),
      child: LayeredPage(
        header: _StreamerHeader(streamer: widget.streamer),
        child: NetworkEmoteList(
          key: ValueKey(_open.id),
          createPager: (_) => EmoteSetPager(_open.id),
          onFetched: (emotes) {
            if (_firstPage.isEmpty) setState(() => _firstPage = emotes);
          },
        ),
      ),
    );
  }
}

class _StreamerHeader extends StatelessWidget {
  final Streamer streamer;

  const _StreamerHeader({required this.streamer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: kStreamerHeaderSpacing,
        children: [
          StreamerAvatar(streamer: streamer),
          Flexible(
            child: Text(
              streamer.name,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontSize: kStreamerNameFontSize),
            ),
          ),
        ],
      ),
    );
  }
}
