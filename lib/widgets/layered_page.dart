import 'package:flutter/services.dart';

import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

// Fixed logo header in the background; lists built with [sheetSlivers]
// scroll their rounded card over it
class LayeredPage extends StatefulWidget {
  final Widget child;
  final void Function() onSettingsPressed;

  const LayeredPage({
    super.key,
    required this.child,
    required this.onSettingsPressed,
  });

  @override
  State<LayeredPage> createState() => _LayeredPageState();
}

class _LayeredPageState extends State<LayeredPage> {
  // How far the card has scrolled up over the header
  final _offset = ValueNotifier(0.0);

  bool _onScroll(ScrollUpdateNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _offset.value = notification.metrics.pixels.clamp(
        0.0,
        kLayerHeaderHeight,
      );
    }
    return false;
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerColor = headerColorOf(context);

    final overlayStyle = Theme.of(context).brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle.copyWith(statusBarColor: headerColor),
      child: ColoredBox(
        color: headerColor,
        child: Stack(
          children: [
            Positioned(
              top: topInset,
              left: 0,
              right: 0,
              height: kLayerHeaderHeight,
              child: Center(
                child: Image.asset(
                  "assets/icons/logo.png",
                  width: kLayerLogoSize,
                  height: kLayerLogoSize,
                ),
              ),
            ),
            Positioned.fill(
              // Swapping or reloading a list changes its metrics without
              // scrolling it, so listen to both
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (notification) =>
                    _onScroll(notification.asScrollUpdate()),
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: _onScroll,
                  child: widget.child,
                ),
              ),
            ),
            // Settings sits above the list so it can be tapped, clipped to
            // the part of the header the card hasn't covered yet
            ValueListenableBuilder(
              valueListenable: _offset,
              builder: (context, offset, child) => Positioned(
                top: topInset,
                right: kLayerButtonInset,
                width: kLayerHeaderHeight,
                height: kLayerHeaderHeight - offset,
                child: child!,
              ),
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: kLayerHeaderHeight,
                  child: SizedBox(
                    height: kLayerHeaderHeight,
                    child: IconButton(
                      tooltip: "Settings",
                      iconSize: kDefaultIconSize,
                      icon: const Icon(Icons.settings_rounded),
                      onPressed: widget.onSettingsPressed,
                    ),
                  ),
                ),
              ),
            ),
            if (topInset > 0)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topInset,
                child: ColoredBox(color: headerColor),
              ),
          ],
        ),
      ),
    );
  }
}

const _sheetRadius = BorderRadius.vertical(top: Radius.circular(kLayerRadius));

// The gap at the top lets the header behind the list show through
List<Widget> sheetSlivers(BuildContext context, List<Widget> content) {
  final colorScheme = Theme.of(context).colorScheme;
  final topInset = MediaQuery.paddingOf(context).top;

  return [
    SliverToBoxAdapter(child: SizedBox(height: topInset + kLayerHeaderHeight)),
    DecoratedSliver(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: _sheetRadius,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: kDefaultPadding)),
          ...content,
        ],
      ),
    ),
    SliverFillRemaining(
      hasScrollBody: false,
      child: ColoredBox(color: colorScheme.surface),
    ),
  ];
}

class SheetCard extends StatelessWidget {
  final Widget child;

  const SheetCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: MediaQuery.paddingOf(context).top + kLayerHeaderHeight,
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: _sheetRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: kDefaultPadding),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

// Matches the floating bar's tint. Nothing sits behind the header, so it
// doesn't need the blur.
Color headerColorOf(BuildContext context) {
  final colorScheme = Theme.of(context).colorScheme;
  return Color.alphaBlend(
    colorScheme.surfaceContainer.withValues(alpha: kFloatingBarOpacity),
    colorScheme.surface,
  );
}
