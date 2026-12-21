import 'dart:ui';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/widgets/clearable_textfield.dart';
import 'package:material_ui/material_ui.dart';

class FloatingBar extends StatelessWidget {
  final Category category;
  final bool searching;
  final void Function(Category category) onCategoryChanged;
  final void Function(bool searching) onSearchToggled;
  final void Function(String query) onQueryChanged;

  const FloatingBar({
    Key? key,
    required this.category,
    required this.searching,
    required this.onCategoryChanged,
    required this.onSearchToggled,
    required this.onQueryChanged,
  }) : super(key: key);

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
                child: AnimatedSwitcher(
                  duration: kFloatingBarSwitchTime,
                  child: searching
                      ? _buildSearch(context)
                      : _buildFeeds(context),
                ),
              ),
            ),
          ),
        ),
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
          child: ShaderMask(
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
              padding: kFloatingBarChipListPadding,
              child: Row(
                children: [
                  for (final feed in kFeedCategories)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: kFloatingBarChipSpacing,
                      ),
                      child: ChoiceChip(
                        label: Text(kCategoryLabels[feed]!),
                        selected: category == feed,
                        showCheckmark: false,
                        selectedColor: colorScheme.secondary,
                        backgroundColor: Colors.transparent,
                        padding: const EdgeInsets.all(kFloatingBarChipPadding),
                        labelStyle: TextStyle(
                          fontSize: kFloatingBarChipFontSize,
                          fontWeight: FontWeight.w600,
                          color: category == feed
                              ? colorScheme.onSecondary
                              : colorScheme.onSurfaceVariant,
                        ),
                        side: BorderSide(
                          color: category == feed
                              ? colorScheme.secondary
                              : colorScheme.outline.withValues(
                                  alpha: kFloatingBarChipBorderOpacity,
                                ),
                        ),
                        shape: const StadiumBorder(),
                        onSelected: (_) => onCategoryChanged(feed),
                      ),
                    ),
                ],
              ),
            ),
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
            hintText: "Search emotes",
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
