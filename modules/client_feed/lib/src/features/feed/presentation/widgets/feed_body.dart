import 'dart:async';

import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/feed_mode/presentation/widgets/feed_mode_switch.dart';
import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_bar.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_sheet.dart';
import 'package:client_feed/src/common/popular_places/presentation/blocs/popular_places/popular_places_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/feed/feed_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/blocs/search/search_bloc.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_empty_city.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_list.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_load_state.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_entry.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/feed_search_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The feed of the Feed tab (BRQ-03 S1): the list, or its loading, offline,
/// error, rate limit and empty states. Needs a [FeedBloc] above it. A card
/// opens the event page, the organizer the profile route; both are asked of
/// the app through the callbacks. The search bar (BRQ-03 S4), the
/// non-personalized switch (S2) and the filters (S3) sit above all states and
/// reload the feed when a change is saved; they need a `FeedModeBloc`, a
/// `FeedFiltersBloc` and a `FilterOptionsBloc` above it too.
class FeedBody extends StatelessWidget {
  const FeedBody({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.createFilterPanel,
    required this.createSearch,
    required this.createPlaces,
    this.onCreateEvent,
    this.onCreateEventHere,
    super.key,
  });

  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;

  /// Builds the bloc of the filter sheet.
  final FilterPanelBloc Function() createFilterPanel;

  /// Builds the bloc of the search screen.
  final SearchBloc Function() createSearch;

  /// Builds the bloc of the popular places of an empty city.
  final PopularPlacesBloc Function() createPlaces;

  /// "Create an event" (BRQ-04 S1): null while the create-event route is not
  /// registered, which hides the entry points (Story 103.7).
  final VoidCallback? onCreateEvent;

  /// "Create an event here" at a popular place; null like [onCreateEvent].
  final ValueChanged<String>? onCreateEventHere;

  @override
  Widget build(BuildContext context) {
    void reload() => context.read<FeedBloc>().add(const FeedEvent.retried());
    return BlocListener<FeedFiltersBloc, FeedFiltersState>(
      listenWhen: (previous, current) =>
          previous.appliedSerial != current.appliedSerial,
      listener: (context, state) => reload(),
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                KezinSpacing.spacing16,
                KezinSpacing.spacing16,
                KezinSpacing.spacing16,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KezinSpacing.spacing12,
                children: [
                  // Shown only while the non-personalized feed is on (or being
                  // saved); the Settings switch turns it on again.
                  if (context.select<FeedModeBloc, bool>(
                    (bloc) =>
                        bloc.state.mode == FeedMode.nonPersonalized ||
                        bloc.state.saving,
                  ))
                    FeedModeSwitch(onApplied: reload),
                  FeedFilterBar(
                    createPanel: createFilterPanel,
                    field: FeedSearchEntry(
                      onOpen: () => unawaited(
                        FeedSearchRoute.open(
                          context,
                          createSearch: createSearch,
                          createFilterPanel: createFilterPanel,
                          onOpenEvent: onOpenEvent,
                          onOpenOrganizer: onOpenOrganizer,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: FeedContent(
              onOpenEvent: onOpenEvent,
              onOpenOrganizer: onOpenOrganizer,
              createPlaces: createPlaces,
              onCreateEvent: onCreateEvent,
              onCreateEventHere: onCreateEventHere,
              onWidenFilters: () => unawaited(
                FeedFilterSheet.openAndApply(
                  context,
                  create: createFilterPanel,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The list or the state that replaces it.
class FeedContent extends StatelessWidget {
  const FeedContent({
    required this.onOpenEvent,
    required this.onOpenOrganizer,
    required this.createPlaces,
    required this.onWidenFilters,
    this.onCreateEvent,
    this.onCreateEventHere,
    super.key,
  });

  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String> onOpenOrganizer;
  final PopularPlacesBloc Function() createPlaces;
  final VoidCallback? onCreateEvent;
  final ValueChanged<String>? onCreateEventHere;
  final VoidCallback onWidenFilters;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedBloc, FeedState>(
      builder: (context, state) {
        void retry() => context.read<FeedBloc>().add(const FeedEvent.retried());
        final filters = context.watch<FeedFiltersBloc>().state.filters;
        if (state.events.isNotEmpty) {
          return FeedList(
            state: state,
            onOpenEvent: onOpenEvent,
            onOpenOrganizer: onOpenOrganizer,
            onCreateEvent: onCreateEvent,
            onWidenFilters: filters.isEmpty ? null : onWidenFilters,
          );
        }
        if (state.status.isSuccess) {
          // Filters that match nothing offer to reset them (BRQ-03 A9).
          if (!filters.isEmpty) {
            return Center(
              child: KezinStateView(
                title: context.l10n.feedFilteredEmptyTitle,
                description: context.l10n.feedFilteredEmptyDescription,
                actionLabel: context.l10n.feedFiltersReset,
                onAction: () => context.read<FeedFiltersBloc>().add(
                  const FeedFiltersEvent.applied(FeedFilters.empty),
                ),
              ),
            );
          }
          // No upcoming events in the city (BRQ-03 A12, AC13).
          return FeedEmptyCity(
            createPlaces: createPlaces,
            onRetry: retry,
            onCreateEvent: onCreateEvent,
            onCreateEventHere: onCreateEventHere,
          );
        }
        return FeedLoadState(
          failure: switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            _ => null,
          },
          retrying: state.isRetrying,
          onRetry: retry,
        );
      },
    );
  }
}
