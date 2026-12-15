import 'dart:async';

import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/domain/failures/feed_rate_limited_failure.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/helpers/feed_row.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_card_tile.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_discovery.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_end.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_group_header.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The loaded feed (BRQ-03 S1): "Popular places" and "Near you", an offline
/// banner over the cached first page (A3), the cards grouped by time under
/// section headers, and the end of the feed. As slivers of the feed's scroll
/// view.
class FeedLoadedSlivers extends StatelessWidget {
  const FeedLoadedSlivers({
    required this.state,
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    this.onCreateEvent,
    this.onOpenPlace,
    this.onOpenAllPlaces,
    this.onWidenFilters,
    super.key,
  });

  final FeedState state;
  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;
  final VoidCallback? onCreateEvent;
  final ValueChanged<String>? onOpenPlace;
  final VoidCallback? onOpenAllPlaces;
  final VoidCallback? onWidenFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: FeedDiscovery(
            onOpenPlace: onOpenPlace,
            onOpenAllPlaces: onOpenAllPlaces,
          ),
        ),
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
                return FeedEnd(
                  state: state,
                  onCreateEvent: onCreateEvent,
                  onWidenFilters: onWidenFilters,
                );
              }
              final row = rows[rowIndex];
              final group = row.group;
              final card = row.card;
              if (group != null) return FeedGroupHeader(group: group);
              if (card == null) return const SizedBox.shrink();
              return FeedCardTile(
                card: card,
                onOpenEvent: onOpenEvent,
                onOpenOrganizer: onOpenOrganizer,
              );
            },
          ),
        ),
      ],
    );
  }
}
