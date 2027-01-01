import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/widgets/chip_row.dart';
import 'package:bttvstickers/widgets/clearable_textfield.dart';
import 'package:bttvstickers/widgets/floating_bar_shell.dart';
import 'package:bttvstickers/widgets/selectable_chip.dart';
import 'package:material_ui/material_ui.dart';

class FloatingBar extends StatelessWidget {
  final Category category;
  final bool searching;
  final void Function(Category category) onCategoryChanged;
  final void Function(bool searching) onSearchToggled;
  final void Function(String query) onQueryChanged;

  const FloatingBar({
    super.key,
    required this.category,
    required this.searching,
    required this.onCategoryChanged,
    required this.onSearchToggled,
    required this.onQueryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingBarShell(
      child: AnimatedSwitcher(
        duration: kFloatingBarSwitchTime,
        child: searching ? _buildSearch(context) : _buildFeeds(context),
      ),
    );
  }

  Widget _buildFeeds(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final packSelected = category == Category.added;

    return Row(
      key: const ValueKey("feeds"),
      children: [
        const SizedBox(width: kFloatingBarContentInset),
        IconButton(
          tooltip: "Search",
          icon: const Icon(Icons.search),
          onPressed: () => onSearchToggled(true),
        ),
        Expanded(
          child: ChipRow(
            padding: kFloatingBarChipListPadding,
            children: [
              for (final feed in kFeedCategories)
                SelectableChip(
                  label: kCategoryLabels[feed]!,
                  selected: category == feed,
                  onSelected: () => onCategoryChanged(feed),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: "Your pack",
          isSelected: packSelected,
          icon: const Icon(Icons.layers_outlined),
          selectedIcon: Icon(Icons.layers, color: colorScheme.secondary),
          onPressed: () =>
              onCategoryChanged(packSelected ? Category.top : Category.added),
        ),
        const SizedBox(width: kFloatingBarContentInset),
      ],
    );
  }

  Widget _buildSearch(BuildContext context) {
    return Row(
      key: const ValueKey("search"),
      children: [
        const SizedBox(width: kFloatingBarContentInset),
        IconButton(
          tooltip: "Close search",
          icon: const Icon(Icons.arrow_back),
          onPressed: () => onSearchToggled(false),
        ),
        Expanded(
          child: ClearableTextField(
            hintText: "Search emotes or streamers",
            onChanged: onQueryChanged,
            debounceTime: kDefaultDebounceTime,
            autofocus: true,
          ),
        ),
        const SizedBox(width: kFloatingBarContentInset * 2),
      ],
    );
  }
}
