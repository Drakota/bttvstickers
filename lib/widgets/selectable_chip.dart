import 'package:bttvstickers/constants.dart';
import 'package:material_ui/material_ui.dart';

class SelectableChip extends StatelessWidget {
  final String label;
  final bool selected;
  final void Function() onSelected;

  const SelectableChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: colorScheme.secondary,
      backgroundColor: Colors.transparent,
      padding: const EdgeInsets.all(kFloatingBarChipPadding),
      labelStyle: TextStyle(
        fontSize: kFloatingBarChipFontSize,
        fontWeight: FontWeight.w600,
        color: selected
            ? colorScheme.onSecondary
            : colorScheme.onSurfaceVariant,
      ),
      side: BorderSide(
        color: selected
            ? colorScheme.secondary
            : colorScheme.outline.withValues(
                alpha: kFloatingBarChipBorderOpacity,
              ),
      ),
      shape: const StadiumBorder(),
      onSelected: (_) => onSelected(),
    );
  }
}
