import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_header.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_intro.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_state_slivers.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Everything of the Feed tab in one scroll view (BRQ-03 S1 step 6): the
/// header, the title, the search, the chips, then the list or its state.
/// Pull to refresh runs over all of it and re-tapping the Feed tab scrolls
/// to the top.
class FeedScrollView extends StatefulWidget {
  const FeedScrollView({
    required this.createFilterPanel,
    required this.createSearch,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.onWidenFilters,
    this.onCreateEvent,
    this.onCreateEventHere,
    super.key,
  });

  final FilterPanelBloc Function() createFilterPanel;
  final SearchBloc Function() createSearch;
  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;
  final VoidCallback onWidenFilters;
  final VoidCallback? onCreateEvent;
  final ValueChanged<String>? onCreateEventHere;

  @override
  State<FeedScrollView> createState() => _FeedScrollViewState();
}

class _FeedScrollViewState extends State<FeedScrollView> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refresh(BuildContext context) {
    final bloc = context.read<FeedBloc>()..add(const FeedEvent.refreshed());
    return bloc.stream.firstWhere((state) => !state.isRefreshing);
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = context.read<CurrentUserReader>().userId != null;
    return MainTabScrollToTop(
      controller: _controller,
      child: KezinRefreshIndicator(
        onRefresh: () => _refresh(context),
        child: CustomScrollView(
          controller: _controller,
          // The platform's physics, so the pull is felt as an overscroll and
          // short lists can be pulled.
          physics: AlwaysScrollableScrollPhysics(
            parent: ScrollConfiguration.of(context).getScrollPhysics(context),
          ),
          slivers: [
            const SliverToBoxAdapter(child: FeedHeader()),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: KezinSpacing.spacing16,
              ),
              sliver: SliverToBoxAdapter(
                child: FeedIntro(
                  signedIn: signedIn,
                  createFilterPanel: widget.createFilterPanel,
                  createSearch: widget.createSearch,
                  onOpenEvent: widget.onOpenEvent,
                  onOpenOrganizer: widget.onOpenOrganizer,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: KezinSpacing.spacing24),
            ),
            FeedStateSlivers(
              onOpenEvent: widget.onOpenEvent,
              onOpenOrganizer: widget.onOpenOrganizer,
              onWidenFilters: widget.onWidenFilters,
              onCreateEvent: widget.onCreateEvent,
              onCreateEventHere: widget.onCreateEventHere,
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
    );
  }
}
