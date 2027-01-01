import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/widgets/animated_badge.dart';
import 'package:bttvstickers/widgets/emote_image.dart';
import 'package:bttvstickers/widgets/provider_mark.dart';
import 'package:material_ui/material_ui.dart';

class EmoteTile extends StatefulWidget {
  final Emote emote;
  final bool selected;
  final bool added;
  final bool showProvider;
  final bool paused;
  final void Function() onTap;
  final void Function()? onLongPress;

  const EmoteTile({
    super.key,
    required this.emote,
    this.selected = false,
    this.added = false,
    this.showProvider = false,
    this.paused = false,
    required this.onTap,
    this.onLongPress,
  });

  @override
  State<EmoteTile> createState() => _EmoteTileState();
}

class _EmoteTileState extends State<EmoteTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = widget.selected;
    const radius = BorderRadius.all(Radius.circular(kEmoteTileBorderRadius));

    final background = selected
        ? Color.alphaBlend(
            colorScheme.secondary.withValues(alpha: kEmoteTileSelectedOpacity),
            colorScheme.surfaceContainerHighest,
          )
        : colorScheme.surfaceContainerHighest;
    final borderColor = selected
        ? colorScheme.secondary
        : colorScheme.outline.withValues(alpha: kEmoteTileBorderOpacity);

    return AnimatedScale(
      scale: _pressed ? kEmoteTilePressedScale : 1.0,
      duration: kEmoteTileStateTime,
      child: AnimatedContainer(
        duration: kEmoteTileStateTime,
        decoration: BoxDecoration(
          color: background,
          borderRadius: radius,
          border: Border.all(
            color: borderColor,
            width: selected
                ? kEmoteTileSelectedBorderWidth
                : kEmoteTileBorderWidth,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: kEmoteTilePadding,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Narrow screens don't have room for the full height
                        Flexible(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              EmoteImage(
                                imageUrl: widget.emote.imageUrl,
                                paused: widget.paused,
                              ),
                              if (widget.showProvider)
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: ProviderMark(
                                    provider: widget.emote.provider,
                                  ),
                                ),
                              // Spreads the corners out to the tile's
                              const SizedBox(width: double.infinity),
                            ],
                          ),
                        ),
                        const SizedBox(height: kEmoteTileImageSubtitleSpacing),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.emote.code,
                            maxLines: 1,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: selected
                                      ? colorScheme.onSurface
                                      : colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.paused && widget.emote.isAnimated)
                  const Positioned(
                    top: kEmoteTileBadgeInset,
                    left: kEmoteTileBadgeInset,
                    child: AnimatedBadge(),
                  ),
                if (selected)
                  Positioned(
                    top: kEmoteTileCheckInset,
                    right: kEmoteTileCheckInset,
                    child: Container(
                      width: kEmoteTileCheckSize,
                      height: kEmoteTileCheckSize,
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        size: kEmoteTileCheckIconSize,
                        color: colorScheme.onSecondary,
                      ),
                    ),
                  )
                else if (widget.added)
                  Positioned(
                    top: kEmoteTileDotInset,
                    right: kEmoteTileDotInset,
                    child: Container(
                      width: kEmoteTileDotSize,
                      height: kEmoteTileDotSize,
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
