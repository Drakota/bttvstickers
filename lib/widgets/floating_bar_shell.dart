import 'dart:ui';

import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

/// The blurred pill behind the controls at the bottom of a page.
class FloatingBarShell extends StatelessWidget {
  final Widget child;

  const FloatingBarShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const shape = StadiumBorder();

    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: kFloatingBarShadowColor,
            blurRadius: kFloatingBarShadowBlur,
            offset: kFloatingBarShadowOffset,
          ),
        ],
      ),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: kFloatingBarBlur,
            sigmaY: kFloatingBarBlur,
          ),
          child: Material(
            color: colorScheme.surfaceContainer.withValues(
              alpha: kFloatingBarOpacity,
            ),
            shape: StadiumBorder(
              side: BorderSide(
                color: colorScheme.onSurface.withValues(
                  alpha: kFloatingBarBorderOpacity,
                ),
              ),
            ),
            child: SizedBox(
              height: kFloatingBarHeight,
              child: IconTheme.merge(
                data: const IconThemeData(size: kDefaultIconSize),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
