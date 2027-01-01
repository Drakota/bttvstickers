import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/screens/settings_screen.dart';
import 'package:bttvstickers/services/emotes/bttv_feed.dart';
import 'package:bttvstickers/services/emotes/emote_search.dart';
import 'package:bttvstickers/widgets/added_emote_list.dart';
import 'package:bttvstickers/widgets/floating_bar.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:bttvstickers/widgets/network_emote_list.dart';
import 'package:bttvstickers/widgets/pack_button.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Category category = Category.top;
  bool searching = false;
  String query = "";

  void _onSearchToggled(bool value) {
    setState(() {
      searching = value;
      query = "";
    });
  }

  void _onQueryChanged(String value) => setState(() => query = value.trim());

  Widget _buildPage(Widget list) {
    return LayeredPage(
      onSettingsPressed: () => Navigator.push(context, SettingsScreen.route()),
      child: list,
    );
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;

    return PopScope(
      // Search isn't a route, so the back button has to close it here
      canPop: !searching,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onSearchToggled(false);
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Keeps the feed and its scroll position while searching
            IndexedStack(
              index: searching ? 1 : 0,
              sizing: StackFit.expand,
              children: [
                _buildPage(
                  category == Category.added
                      ? const AddedEmoteList()
                      : NetworkEmoteList(
                          key: ValueKey(category),
                          createPager: (_) => BttvFeed(category),
                        ),
                ),
                if (searching)
                  _buildPage(
                    NetworkEmoteList(
                      key: ValueKey(query),
                      showProvider: true,
                      createPager: (onFailure) => EmoteSearch(
                        query: query,
                        onProviderFailed: onFailure,
                      ),
                    ),
                  ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height:
                  kFloatingBarScrimHeight +
                  MediaQuery.paddingOf(context).bottom,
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
                    FloatingBar(
                      category: category,
                      searching: searching,
                      onCategoryChanged: (value) => setState(() {
                        category = value;
                      }),
                      onSearchToggled: _onSearchToggled,
                      onQueryChanged: _onQueryChanged,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
