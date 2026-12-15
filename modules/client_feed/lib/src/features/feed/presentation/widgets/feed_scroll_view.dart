import 'dart:async';

import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_header.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_intro.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_refresh_gap.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_state_slivers.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Everything of the Feed tab in one scroll view (BRQ-03 S1 step 6): the
/// header, the title, the search, the chips, then the list or its state.
/// While the page is pulled to refresh, everything down to the chips stays in
/// place and the spinner opens below the chips. Re-tapping the Feed tab
/// scrolls to the top.
class FeedScrollView extends StatefulWidget {
  const FeedScrollView({
    required this.createFilterPanel,
    required this.createSearch,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.onWidenFilters,
    this.onCreateEvent,
    this.onOpenPlace,
    this.onOpenAllPlaces,
    super.key,
  });

  final FilterPanelBloc Function() createFilterPanel;
  final SearchBloc Function() createSearch;
  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;
  final VoidCallback onWidenFilters;
  final VoidCallback? onCreateEvent;
  final ValueChanged<String>? onOpenPlace;
  final VoidCallback? onOpenAllPlaces;

  @override
  State<FeedScrollView> createState() => _FeedScrollViewState();
}

class _FeedScrollViewState extends State<FeedScrollView> {
  final ScrollController _controller = ScrollController();

  /// The part above the list: the header, the title, the search, the chips.
  final GlobalKey _topKey = GlobalKey();

  /// Height of that part, the line the refresh spinner slides out of.
  double _topExtent = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Measures the top when a drag starts, before the spinner can show: its
  /// height changes with the banners, the chips and the text size.
  bool _onScrollStart(ScrollStartNotification notification) {
    // Other starts may come during layout, when no size may be read.
    if (notification.dragDetails == null) return false;
    final extent = _topKey.currentContext?.size?.height;
    if (extent != null && extent != _topExtent) {
      setState(() => _topExtent = extent);
    }
    return false;
  }

  /// Reloads the feed, and the mode with it: Settings may have changed it.
  Future<void> _refresh(BuildContext context) {
    context.read<FeedModeBloc>().add(const FeedModeEvent.started());
    final bloc = context.read<FeedBloc>()..add(const FeedEvent.refreshed());
    return bloc.stream.firstWhere((state) => !state.isRefreshing);
  }

  @override
  Widget build(BuildContext context) {
    CurrentViewerScope.watchUserId(context);
    final signedIn = context.read<CurrentUserReader>().userId != null;
    return MainTabScrollToTop(
      controller: _controller,
      child: KezinRefreshIndicator(
        onRefresh: () => _refresh(context),
        edgeOffset: _topExtent,
        displacement: KezinSpacing.spacing8,
        child: NotificationListener<ScrollStartNotification>(
          onNotification: _onScrollStart,
          child: CustomScrollView(
            controller: _controller,
            // The platform's physics, so the pull is felt as an overscroll and
            // short lists can be pulled.
            physics: AlwaysScrollableScrollPhysics(
              parent: ScrollConfiguration.of(context).getScrollPhysics(context),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: KezinOverscrollPin(
                  child: Column(
                    key: _topKey,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const FeedHeader(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: KezinSpacing.spacing16,
                        ),
                        child: FeedIntro(
                          signedIn: signedIn,
                          createFilterPanel: widget.createFilterPanel,
                          createSearch: widget.createSearch,
                          onOpenEvent: widget.onOpenEvent,
                          onOpenOrganizer: widget.onOpenOrganizer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: FeedRefreshGap()),
              FeedStateSlivers(
                onOpenEvent: widget.onOpenEvent,
                onOpenOrganizer: widget.onOpenOrganizer,
                onWidenFilters: widget.onWidenFilters,
                onCreateEvent: widget.onCreateEvent,
                onOpenPlace: widget.onOpenPlace,
                onOpenAllPlaces: widget.onOpenAllPlaces,
              ),
              // The list runs under the floating main navigation; the inset
              // lets its end scroll above the bar.
              SliverToBoxAdapter(
                child: SizedBox(
                  height:
                      KezinSpacing.spacing16 +
                      MediaQuery.paddingOf(context).bottom,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
