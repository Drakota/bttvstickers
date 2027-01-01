import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/screens/settings_screen.dart';
import 'package:bttvstickers/services/emotes/bttv_feed.dart';
import 'package:bttvstickers/services/emotes/emote_search.dart';
import 'package:bttvstickers/widgets/added_emote_list.dart';
import 'package:bttvstickers/widgets/floating_bar.dart';
import 'package:bttvstickers/widgets/floating_page.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:bttvstickers/widgets/network_emote_list.dart';
import 'package:bttvstickers/widgets/streamers/streamer_row.dart';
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
      header: const AppLogo(),
      button: IconButton(
        tooltip: "Settings",
        iconSize: kDefaultIconSize,
        icon: const Icon(Icons.settings_rounded),
        onPressed: () => Navigator.push(context, SettingsScreen.route()),
      ),
      child: list,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Search isn't a route, so the back button has to close it here
      canPop: !searching,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onSearchToggled(false);
      },
      child: FloatingPage(
        bar: FloatingBar(
          category: category,
          searching: searching,
          onCategoryChanged: (value) => setState(() {
            category = value;
          }),
          onSearchToggled: _onSearchToggled,
          onQueryChanged: _onQueryChanged,
        ),
        // Keeps the feed and its scroll position while searching
        child: IndexedStack(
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
                  top: StreamerRow(query: query),
                  createPager: (onFailure) =>
                      EmoteSearch(query: query, onProviderFailed: onFailure),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
