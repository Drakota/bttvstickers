import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/pack.dart';
import 'package:bttvstickers/models/saved_pack.dart';
import 'package:bttvstickers/screens/packs_screen.dart';
import 'package:bttvstickers/widgets/chip_row.dart';
import 'package:bttvstickers/widgets/packs/new_pack.dart';
import 'package:bttvstickers/widgets/packs/save_to_pack.dart';
import 'package:bttvstickers/widgets/selectable_chip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Switches between the packs, above the emotes of the open one.
class PackTabs extends StatelessWidget {
  const PackTabs({super.key});

  Future<void> _createPack(BuildContext context) async {
    final pack = await askNewPack(context);
    if (pack != null && context.mounted) await saveToPack(context, pack);
  }

  @override
  Widget build(BuildContext context) {
    final pack = Provider.of<Pack>(context);

    return SizedBox(
      height: kPackTabsHeight,
      child: Row(
        children: [
          Expanded(
            child: ChipRow(
              // An empty pack has a page of its own, with its own tabs
              key: const PageStorageKey("pack-tabs"),
              padding: kFloatingBarChipListPadding,
              children: [
                for (final saved in pack.all)
                  _PackTab(
                    key: ValueKey(saved.id),
                    pack: saved,
                    selected: saved.id == pack.open.id,
                    onSelected: () => pack.openPack(saved.id),
                  ),
                SelectableChip(
                  label: "+ $kNewPackLabel",
                  selected: false,
                  onSelected: () => _createPack(context),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: "Edit packs",
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(context, PacksScreen.route()),
          ),
          const SizedBox(width: kFloatingBarContentInset),
        ],
      ),
    );
  }
}

/// Scrolls into view when it gets selected, such as when its pack is new.
class _PackTab extends StatefulWidget {
  final SavedPack pack;
  final bool selected;
  final void Function() onSelected;

  const _PackTab({
    super.key,
    required this.pack,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<_PackTab> createState() => _PackTabState();
}

class _PackTabState extends State<_PackTab> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _showTab();
  }

  @override
  void didUpdateWidget(_PackTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _showTab();
  }

  void _showTab() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    // Only the tabs, and not the page around them
    Scrollable.of(context).position.ensureVisible(
      context.findRenderObject()!,
      alignment: 0.5,
      duration: kFloatingBarSwitchTime,
    );
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kPackTabMaxWidth),
      child: SelectableChip(
        label: widget.pack.name,
        selected: widget.selected,
        onSelected: widget.onSelected,
      ),
    );
  }
}
