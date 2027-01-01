import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:transparent_image/transparent_image.dart';

class EmoteImage extends StatelessWidget {
  final String imageUrl;
  final bool paused;

  const EmoteImage({super.key, required this.imageUrl, required this.paused});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    // Images stay on one frame while animations are disabled. TickerMode would
    // do it too, but it also stops the fade in
    return MediaQuery(
      data: mediaQuery.copyWith(
        disableAnimations: paused || mediaQuery.disableAnimations,
      ),
      child: FadeInImage.memoryNetwork(
        fadeInDuration: kEmoteTileFadeInTime,
        image: imageUrl,
        placeholder: kTransparentImage,
        height: kEmoteTileImageHeight,
        width: kEmoteTileImageWidth,
      ),
    );
  }
}
