import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_category_chips.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_tile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// «Популярные места» (BRQ-04 S7.1): a name search, the category chips and
/// the places grouped "Nature" and "Venues"; a name search shows what it
/// found as one list. A catalog that did not load takes the place of the
/// list with Retry (A21). With [canEnterAddress] the texts point to "Enter
/// address", the bottom action of the picker screen; without it the list is
/// only looked through. Everything loads again in a new interface language
/// (BRQ-14 AC2).
class PlaceListView extends StatelessWidget {
  const PlaceListView({
    required this.onOpen,
    this.canEnterAddress = true,
    super.key,
  });

  final ValueChanged<PlaceSummary> onOpen;
  final bool canEnterAddress;

  static const _inset = EdgeInsets.symmetric(
    horizontal: KezinSpacing.spacing16,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PlaceListBloc>();
    return InterfaceLanguageListener(
      onChanged: (_, languageCode) =>
          bloc.add(PlaceListEvent.languageChanged(languageCode)),
      child: BlocBuilder<PlaceListBloc, PlaceListState>(
        builder: (context, state) {
          final failed = state.status.isError;
          return ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              top: KezinSpacing.spacing16,
              bottom:
                  KezinSpacing.spacing24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Padding(
                padding: _inset,
                child: KezinSearchBar(
                  placeholder: l10n.eventPlaceSearchLabel,
                  enabled: !failed,
                  onChanged: (value) =>
                      bloc.add(PlaceListEvent.queryChanged(value)),
                ),
              ),
              if (!failed) ...[
                const SizedBox(height: KezinSpacing.spacing24),
                const PlaceCategoryChips(),
              ],
              const SizedBox(height: KezinSpacing.spacing24),
              Padding(
                padding: _inset,
                child: switch (state.status) {
                  ErrorStateStatus() => KezinStateView(
                    illustration: StatusIllustration.offline,
                    title: l10n.eventPlaceCatalogErrorTitle,
                    description: canEnterAddress
                        ? l10n.eventPlaceCatalogErrorDescription
                        : l10n.eventPlaceBrowseErrorDescription,
                    actionLabel: l10n.eventPlaceRetry,
                    onAction: () => bloc.add(const PlaceListEvent.started()),
                  ),
                  SuccessStateStatus() when state.places.isEmpty =>
                    KezinStateView(
                      illustration: StatusIllustration.empty,
                      title: l10n.eventPlaceEmptyTitle,
                      description: switch ((
                        state.isSearchResult,
                        canEnterAddress,
                      )) {
                        (true, true) => l10n.eventPlaceEmptyDescription,
                        (true, false) => l10n.eventPlaceBrowseEmptyDescription,
                        (false, true) =>
                          l10n.eventPlaceEmptyCategoryDescription,
                        (false, false) =>
                          l10n.eventPlaceBrowseEmptyCategoryDescription,
                      },
                    ),
                  SuccessStateStatus() when state.isSearchResult =>
                    PlaceSearchResults(
                      places: state.places,
                      eventAt: bloc.params.startAt,
                      canEnterAddress: canEnterAddress,
                      onOpen: onOpen,
                    ),
                  SuccessStateStatus() => PlaceGroups(
                    places: state.places,
                    eventAt: bloc.params.startAt,
                    onOpen: onOpen,
                  ),
                  _ => const KezinSkeleton(type: KezinSkeletonType.card),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The two groups of places, each with a heading.
class PlaceGroups extends StatelessWidget {
  const PlaceGroups({
    required this.places,
    required this.onOpen,
    this.eventAt,
    super.key,
  });

  final List<PlaceSummary> places;
  final ValueChanged<PlaceSummary> onOpen;

  /// The event start the hours are shown for.
  final DateTime? eventAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nature = places.where((place) => place.isNature);
    final venues = places.where((place) => !place.isNature);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        if (nature.isNotEmpty)
          KezinSectionHeader(
            title: l10n.eventPlaceGroupNature,
            description: l10n.eventPlaceGroupNatureHint,
          ),
        for (final place in nature)
          PlaceTile(place: place, eventAt: eventAt, onTap: () => onOpen(place)),
        if (venues.isNotEmpty)
          KezinSectionHeader(
            title: l10n.eventPlaceGroupVenues,
            description: l10n.eventPlaceGroupVenuesHint,
          ),
        for (final place in venues)
          PlaceTile(place: place, eventAt: eventAt, onTap: () => onOpen(place)),
      ],
    );
  }
}

/// What a name search found, with the way out for a place that is not in
/// the catalog.
class PlaceSearchResults extends StatelessWidget {
  const PlaceSearchResults({
    required this.places,
    required this.onOpen,
    required this.canEnterAddress,
    this.eventAt,
    super.key,
  });

  final List<PlaceSummary> places;
  final ValueChanged<PlaceSummary> onOpen;

  /// Shows the hint about "Enter address" under the results.
  final bool canEnterAddress;

  /// The event start the hours are shown for.
  final DateTime? eventAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        KezinSectionHeader(title: l10n.eventPlaceFound(places.length)),
        for (final place in places)
          PlaceTile(place: place, eventAt: eventAt, onTap: () => onOpen(place)),
        if (canEnterAddress)
          Text(
            l10n.eventPlaceNotInCatalog,
            style: context.kezinText.bodySmall?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
