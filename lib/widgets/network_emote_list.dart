import 'dart:io';

import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/models/emote.dart';
import 'package:bttvstickers/services/emotes/emote_pager.dart';
import 'package:bttvstickers/services/error_reporter.dart';
import 'package:bttvstickers/widgets/emote_grid.dart';
import 'package:bttvstickers/widgets/layered_page.dart';
import 'package:bttvstickers/widgets/error_card.dart';
import 'package:bttvstickers/widgets/network_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Lists the emotes of one pager. Give it a key that changes with what the
/// pager fetches, so that a new list starts over and drops late answers.
class NetworkEmoteList extends StatefulWidget {
  /// Gets a callback for failures that don't keep a page from loading.
  final EmotePager Function(
    void Function(Object error, StackTrace stack) onFailure,
  )
  createPager;
  final bool showProvider;

  /// Scrolls with the emotes, above them.
  final Widget? top;
  final void Function(List<Emote> emotes)? onFetched;

  const NetworkEmoteList({
    super.key,
    required this.createPager,
    this.showProvider = false,
    this.top,
    this.onFetched,
  });

  @override
  State<NetworkEmoteList> createState() => _NetworkEmoteListState();
}

class _NetworkEmoteListState extends State<NetworkEmoteList> {
  final ScrollController _scrollController = ScrollController();
  late final ErrorReporter _errorReporter;
  late final EmotePager _pager;
  final List<Emote> _emotes = [];
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _errorReporter = Provider.of<ErrorReporter>(context, listen: false);
    _pager = widget.createPager(_report);
    _scrollController.addListener(_scrollListener);
    _fetchNext();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchNext() async {
    if (_loading || !_pager.hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final emotes = await _pager.fetchNext();
      if (!mounted) return;
      setState(() => _emotes.addAll(emotes));
      widget.onFetched?.call(emotes);
    } catch (error, stack) {
      _report(error, stack);
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _report(Object error, StackTrace stack) {
    // Being offline isn't a problem with the app
    if (error is SocketException) return;
    _errorReporter.report(error, stack, reason: 'while fetching emotes');
  }

  void _scrollListener() {
    // If we are at the bottom of the scroller fetch more emotes
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 50) {
      _fetchNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return SheetCard(
        child: Padding(
          // Stop above the floating bar
          padding: EdgeInsets.fromLTRB(
            kDefaultPadding,
            0.0,
            kDefaultPadding,
            kFloatingBarInset + MediaQuery.paddingOf(context).bottom,
          ),
          // Device not connected to the internet
          child: error is SocketException
              ? NetworkCard(onRefreshPressed: _fetchNext)
              : ErrorCard(onRefreshPressed: _fetchNext),
        ),
      );
    }
    return CustomScrollView(
      controller: _scrollController,
      slivers: sheetSlivers(context, [
        if (widget.top case final top?) SliverToBoxAdapter(child: top),
        EmoteGrid(
          emotes: _emotes,
          bottomPadding: kDefaultPadding,
          showProvider: widget.showProvider,
        ),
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
  }
}
