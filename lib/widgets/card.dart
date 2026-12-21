import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

class Card extends StatelessWidget {
  final Widget? child;
  final void Function() onTap;
  final Color? color;
  final Border? border;
  final bool addPadding;

  const Card({
    super.key,
    this.child,
    this.color,
    this.border,
    this.addPadding = true,
    this.onTap = _doNothing,
  });

  static void _doNothing() {}

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(
            Radius.circular(kDefaultBorderRadius),
          ),
          border: border,
          color: color ?? Theme.of(context).colorScheme.surfaceContainer,
        ),
        child: InkWell(
          borderRadius: const BorderRadius.all(
            Radius.circular(kDefaultBorderRadius),
          ),
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            child: addPadding
                ? Padding(
                    padding: const EdgeInsets.all(kDefaultPadding + 10.0),
                    child: child,
                  )
                : child,
          ),
        ),
      ),
    );
  }
}
