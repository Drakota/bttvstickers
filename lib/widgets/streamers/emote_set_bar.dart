import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/streamer.dart';
import 'package:bttvstickers/widgets/chip_row.dart';
import 'package:bttvstickers/widgets/floating_bar_shell.dart';
import 'package:bttvstickers/widgets/selectable_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Switches between a streamer's emote sets.
class EmoteSetBar extends StatelessWidget {
  final List<EmoteSet> sets;
  final EmoteSet open;
  final void Function(EmoteSet set) onOpened;

  /// Null when the open set is too big to select at once.
  final void Function()? onSelectAll;

  const EmoteSetBar({
    super.key,
    required this.sets,
    required this.open,
    required this.onOpened,
    required this.onSelectAll,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingBarShell(
      child: Row(
        children: [
          const SizedBox(width: kFloatingBarContentInset),
          IconButton(
            tooltip: "Back",
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: ChipRow(
              padding: kFloatingBarChipListPadding,
              children: [
                for (final set in sets)
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kStreamerChipMaxWidth,
                    ),
                    child: SelectableChip(
                      label: set.name,
                      selected: set == open,
                      onSelected: () => onOpened(set),
                    ),
                  ),
              ],
            ),
          ),
          if (onSelectAll case final onSelectAll?)
            IconButton(
              tooltip: "Select all",
              icon: const Icon(Icons.select_all),
              onPressed: onSelectAll,
            ),
          const SizedBox(width: kFloatingBarContentInset),
        ],
      ),
    );
  }
}
