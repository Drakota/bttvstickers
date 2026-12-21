import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/category.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/services/fetch_emotes.dart';
import 'package:bttvstickers/widgets/emote_grid.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:bttvstickers/widgets/error_card.dart';
import 'package:bttvstickers/widgets/network_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class NetworkEmoteList extends StatefulWidget {
  final Category category;
  final String? query;

  const NetworkEmoteList({super.key, required this.category, this.query});

  @override
  State<NetworkEmoteList> createState() => _NetworkEmoteListState();
}

class _NetworkEmoteListState extends State<NetworkEmoteList> {
  Future<List<Emote>>? _futureEmotes;
  List<Emote> _emotes = [];
  final ScrollController _scrollController = ScrollController();
  int _offset = 0;
  bool _loading = false;
  // Changes with the category or the query, to spot outdated responses
  int _generation = 0;

  Future<List<Emote>> getEmotes() async {
    final generation = _generation;
    final errorReporter = Provider.of<ErrorReporter>(context, listen: false);
    setState(() {
      _loading = true;
    });
    var before = _emotes.isNotEmpty
        ? (widget.category == Category.shared)
              ? _emotes.last.id
              : _emotes.last.paginationId
        : null;
    var query = (widget.query != null && widget.query!.length >= 3)
        ? widget.query
        : null;
    List<Emote> result;
    try {
      result = await fetchEmotes(
        category: widget.category,
        query: query,
        // Pagination with offset seems to only work for
        // shared emotes with a query
        offset: query != null ? _offset : null,
        // The API for shared needs to know the last id of our
        // list of emotes to paginate
        before: before,
      );
    } on SocketException {
      // Being offline isn't a problem with the app
      rethrow;
    } catch (error, stack) {
      errorReporter.report(error, stack, reason: 'while fetching emotes');
      rethrow;
    }
    if (generation != _generation) return _emotes;

    if (widget.category == Category.global && _emotes.isNotEmpty) {
      // The API for global always return the same data even if we have
      // an offset (no empty array), so if the category is global and we
      // already fetched something just return an empty array
      result = [];
    }
    setState(() {
      // Even when passing a limit the API return different result length
      // So we move the offset by the length of what we receive
      // to prevent from skipping some emotes
      _loading = false;
      _emotes += result;
      _offset += result.length + 1;
    });
    return _emotes;
  }

  void _refresh() => _futureEmotes = getEmotes();

  void _scrollListener() {
    // If we are at the bottom of the scroller fetch more emotes
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      // Prvevent refetching if we are already fetching a page
      if (!_loading) {
        _futureEmotes = getEmotes();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // If we are not on the HomeScreen don't load initial emotes
    if (widget.query == null) {
      _futureEmotes = getEmotes();
    }
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(NetworkEmoteList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.category != oldWidget.category ||
        widget.query != oldWidget.query) {
      _generation++;
      _offset = 0;
      _emotes.clear();
      _loading = false;
      _futureEmotes = widget.query != "" ? getEmotes() : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Emote>>(
      future: _futureEmotes,
      builder: (context, snapshot) {
        // The snapshot keeps its last error while another request runs, and
        // after the search is cleared
        final error = snapshot.connectionState == ConnectionState.done
            ? snapshot.error
            : null;
        if (error != null) {
          Widget card = ErrorCard(onRefreshPressed: _refresh);
          // Device not connected to the internet
          if (error is SocketException) {
            card = NetworkCard(onRefreshPressed: _refresh);
          }
          return SheetCard(
            child: Padding(
              // Stop above the floating bar
              padding: EdgeInsets.fromLTRB(
                kDefaultPadding,
                0.0,
                kDefaultPadding,
                kFloatingBarInset + MediaQuery.paddingOf(context).bottom,
              ),
              child: card,
            ),
          );
        }
        return CustomScrollView(
          controller: _scrollController,
          slivers: sheetSlivers(context, [
            EmoteGrid(emotes: _emotes, bottomPadding: kDefaultPadding),
            if (_loading)
              const SliverPadding(
                padding: EdgeInsets.all(kDefaultPadding),
                sliver: SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            // Lets the last row scroll above the floating bar
            const SliverToBoxAdapter(
              child: SizedBox(height: kFloatingBarClearance),
            ),
          ]),
        );
      },
    );
  }
}
