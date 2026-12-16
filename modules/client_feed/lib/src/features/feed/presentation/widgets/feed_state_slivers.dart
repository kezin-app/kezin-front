import 'dart:async';

import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_centered_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_empty_city.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_load_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_loaded_slivers.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The list, or the state that replaces it (BRQ-03 S1): the loaded feed, the
/// empty city (A12), filters that match nothing (A9), or the loading,
/// offline, error and rate limit states. As slivers under the header, the
/// title and the search of the feed.
class FeedStateSlivers extends StatelessWidget {
  const FeedStateSlivers({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.onWidenFilters,
    this.onCreateEvent,
    this.onOpenPlace,
    this.onOpenAllPlaces,
    super.key,
  });

  final FutureOr<void> Function(String eventId) onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;
  final VoidCallback onWidenFilters;
  final VoidCallback? onCreateEvent;
  final ValueChanged<String>? onOpenPlace;
  final VoidCallback? onOpenAllPlaces;

  @override
  Widget build(BuildContext context) => BlocBuilder<FeedBloc, FeedState>(
    builder: (context, state) {
      void retry() => context.read<FeedBloc>().add(const FeedEvent.retried());
      final filters = context.watch<FeedFiltersBloc>().state.filters;
      if (state.events.isNotEmpty) {
        return FeedLoadedSlivers(
          state: state,
          onOpenEvent: onOpenEvent,
          onOpenOrganizer: onOpenOrganizer,
          onCreateEvent: onCreateEvent,
          onOpenPlace: onOpenPlace,
          onOpenAllPlaces: onOpenAllPlaces,
          onWidenFilters: filters.isEmpty ? null : onWidenFilters,
        );
      }
      if (state.status.isSuccess) {
        // Filters that match nothing offer to reset them (BRQ-03 A9).
        if (!filters.isEmpty) {
          return SliverToBoxAdapter(
            child: FeedCenteredState(
              child: KezinStateView(
                illustration: StatusIllustration.empty,
                title: context.l10n.feedFilteredEmptyTitle,
                description: context.l10n.feedFilteredEmptyDescription,
                actionLabel: context.l10n.feedFiltersReset,
                onAction: () => context.read<FeedFiltersBloc>().add(
                  const FeedFiltersEvent.applied(FeedFilters.empty),
                ),
              ),
            ),
          );
        }
        // No upcoming events in the city (BRQ-03 A12, AC13).
        return SliverToBoxAdapter(
          child: FeedEmptyCity(
            onRetry: retry,
            onCreateEvent: onCreateEvent,
            onOpenPlace: onOpenPlace,
            onOpenAllPlaces: onOpenAllPlaces,
          ),
        );
      }
      return SliverToBoxAdapter(
        child: FeedCenteredState(
          child: FeedLoadState(
            failure: switch (state.status) {
              ErrorStateStatus(:final failure) => failure,
              _ => null,
            },
            retrying: state.isRetrying,
            onRetry: retry,
          ),
        ),
      );
    },
  );
}
