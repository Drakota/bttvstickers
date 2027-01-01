import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

/// Chips that scroll sideways and fade at both ends.
class ChipRow extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;

  const ChipRow({super.key, required this.children, required this.padding});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        colors: [
          Colors.transparent,
          Colors.black,
          Colors.black,
          Colors.transparent,
        ],
        stops: [0.0, 0.03, 0.93, 1.0],
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: padding,
        child: Row(spacing: kFloatingBarChipSpacing, children: children),
      ),
    );
  }
}
