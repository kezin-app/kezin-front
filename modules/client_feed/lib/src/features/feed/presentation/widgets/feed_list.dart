import 'dart:async';

import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/helpers/feed_row.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_card_tile.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_footer.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_group_header.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The loaded feed (BRQ-03 S1): the cards grouped by time, an offline
/// banner over the cached first page (A3), pull to refresh, the next page
/// at the end and "That's all for now" after the last (A11). Re-tapping the
/// Feed tab scrolls to the top.
class FeedList extends StatefulWidget {
  const FeedList({
    required this.state,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    super.key,
  });

  final FeedState state;
  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  @override
  State<FeedList> createState() => _FeedListState();
}

class _FeedListState extends State<FeedList> {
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
    final l10n = context.l10n;
    final state = widget.state;
    final rows = buildFeedRows(state.events);
    final failure = state.refreshFailure;
    final banners = [
      if (state.fromCache)
        KezinBanner(
          title: l10n.feedOfflineBanner,
          tone: KezinBannerTone.offline,
          primaryActionLabel: l10n.feedRetry,
          onPrimaryAction: () =>
              context.read<FeedBloc>().add(const FeedEvent.refreshed()),
        ),
      if (failure != null)
        KezinBanner(
          title: failure is FeedRateLimitedFailure
              ? l10n.feedRateLimitedTitle
              : l10n.feedRefreshFailed,
          message: failure is FeedRateLimitedFailure
              ? l10n.feedRateLimitedDescription
              : null,
          tone: KezinBannerTone.error,
        ),
    ];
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
            SliverPadding(
              padding: const EdgeInsets.all(KezinSpacing.spacing16),
              sliver: SliverList.separated(
                itemCount: banners.length + rows.length + 1,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: KezinSpacing.spacing12),
                itemBuilder: (context, index) {
                  if (index < banners.length) return banners[index];
                  final rowIndex = index - banners.length;
                  if (rowIndex == rows.length) {
                    return FeedFooter(
                      hasNext: state.hasNext,
                      isLoadingMore: state.isLoadingMore,
                      loadMoreFailed: state.loadMoreFailure != null,
                      onLoadMore: () => context.read<FeedBloc>().add(
                        const FeedEvent.nextPageRequested(),
                      ),
                    );
                  }
                  final row = rows[rowIndex];
                  final group = row.group;
                  final card = row.card;
                  if (group != null) return FeedGroupHeader(group: group);
                  if (card == null) return const SizedBox.shrink();
                  return FeedCardTile(
                    card: card,
                    onOpenEvent: widget.onOpenEvent,
                    onOpenOrganizer: widget.onOpenOrganizer,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
