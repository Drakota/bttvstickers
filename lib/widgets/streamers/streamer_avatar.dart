import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/streamer.dart';
import 'package:material_ui/material_ui.dart';

class StreamerAvatar extends StatelessWidget {
  final Streamer streamer;

  const StreamerAvatar({super.key, required this.streamer});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final url = streamer.avatarUrl;

    return CircleAvatar(
      radius: kStreamerAvatarRadius,
      backgroundColor: colorScheme.surfaceContainerHighest,
      foregroundColor: colorScheme.onSurfaceVariant,
      foregroundImage: url == null ? null : NetworkImage(url),
      // The icon shows instead
      onForegroundImageError: url == null ? null : (_, _) {},
      child: const Icon(Icons.person, size: kStreamerAvatarRadius),
    );
  }
}
