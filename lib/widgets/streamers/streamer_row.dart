import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/streamer.dart';
import 'package:bttvstickers/screens/streamer_screen.dart';
import 'package:bttvstickers/services/emotes/seven_tv_streamers.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/widgets/chip_row.dart';
import 'package:bttvstickers/widgets/streamers/streamer_avatar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The streamers matching a search. Takes no room when there are none, or when
/// they can't be loaded. Give it a key that changes with [query].
class StreamerRow extends StatefulWidget {
  final String query;

  const StreamerRow({super.key, required this.query});

  @override
  State<StreamerRow> createState() => _StreamerRowState();
}

class _StreamerRowState extends State<StreamerRow> {
  List<Streamer> _streamers = const [];

  @override
  void initState() {
    super.initState();
    if (widget.query.isNotEmpty) _search();
  }

  Future<void> _search() async {
    final errorReporter = Provider.of<ErrorReporter>(context, listen: false);
    try {
      final streamers = await searchStreamers(widget.query);
      if (mounted) setState(() => _streamers = streamers);
    } on SocketException {
      // Being offline isn't a problem with the app
    } catch (error, stack) {
      errorReporter.report(error, stack, reason: 'while searching streamers');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_streamers.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: kStreamerRowPadding,
      child: ChipRow(
        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
        children: [
          for (final streamer in _streamers)
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: kStreamerChipMaxWidth,
              ),
              child: ActionChip(
                avatar: StreamerAvatar(streamer: streamer),
                label: Text(streamer.name),
                shape: const StadiumBorder(),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outline
                      .withValues(alpha: kFloatingBarChipBorderOpacity),
                ),
                onPressed: () =>
                    Navigator.push(context, StreamerScreen.route(streamer)),
              ),
            ),
        ],
      ),
    );
  }
}
