import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/models/settings.dart';
import 'package:bttvstickers/widgets/emote_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> showEmoteDetails(BuildContext context, Emote emote) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      // Short screens can't fit it in the default half of their height
      isScrollControlled: true,
      builder: (context) => EmoteDetails(emote: emote),
    );

class EmoteDetails extends StatelessWidget {
  final Emote emote;

  const EmoteDetails({super.key, required this.emote});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: kEmoteDetailsPadding,
        child: Row(
          children: [
            EmoteImage(
              imageUrl: emote.imageUrl,
              paused: context.select<Settings, bool>(
                (settings) => settings.pauseAnimations,
              ),
              size: kEmoteDetailsImageSize,
            ),
            const SizedBox(width: kEmoteDetailsSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    emote.code,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: kEmoteDetailsSpacing),
                  Text("From ${kProviderLabels[emote.provider]}"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
