import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/widgets/pack_button.dart';
import 'package:material_ui/material_ui.dart';

/// A page to pick emotes from, with a bar and the save button floating over it.
class FloatingPage extends StatelessWidget {
  final Widget bar;
  final Widget child;

  const FloatingPage({super.key, required this.bar, required this.child});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: child),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height:
                kFloatingBarScrimHeight + MediaQuery.paddingOf(context).bottom,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      surface.withValues(alpha: 0.0),
                      surface.withValues(alpha: kFloatingBarScrimOpacity),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: kFloatingBarMargin,
            right: kFloatingBarMargin,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: kFloatingBarMargin),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PackButton(),
                  const SizedBox(height: kPackButtonSpacing),
                  bar,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
