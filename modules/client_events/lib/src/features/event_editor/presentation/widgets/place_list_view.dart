import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_tile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The popular places grouped "Nature" and "Venues", with a name search and
/// a filter by the event's category (BRQ-04 S7.1). A failed catalog keeps
/// "Enter address" one tap away (A21).
class PlaceListView extends StatelessWidget {
  const PlaceListView({
    required this.canFilterByCategory,
    required this.onOpen,
    required this.onEnterAddress,
    super.key,
  });

  final bool canFilterByCategory;
  final ValueChanged<PlaceSummary> onOpen;
  final VoidCallback onEnterAddress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PlaceListBloc>();
    return BlocBuilder<PlaceListBloc, PlaceListState>(
      builder: (context, state) {
        final nature = state.places.where((place) => place.isNature).toList();
        final venues = state.places.where((place) => !place.isNature).toList();
        return ListView(
          padding: const EdgeInsets.all(KezinSpacing.spacing16),
          children: [
            KezinTextField(
              label: l10n.eventPlaceSearchLabel,
              leadingIcon: KezinIcons.search,
              showClearButton: true,
              onChanged: (value) =>
                  bloc.add(PlaceListEvent.queryChanged(value)),
            ),
            if (canFilterByCategory)
              Padding(
                padding: const EdgeInsets.only(top: KezinSpacing.spacing12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: KezinFilterChip(
                    label: l10n.eventPlaceFitsCategory,
                    selected: state.filterByCategory,
                    onSelected: (_) =>
                        bloc.add(const PlaceListEvent.categoryFilterToggled()),
                  ),
                ),
              ),
            const SizedBox(height: KezinSpacing.spacing16),
            switch (state.status) {
              ErrorStateStatus() => KezinAnswerPage(
                status: KezinAnswerPageStatus.error,
                title: l10n.eventPlaceErrorTitle,
                description: l10n.eventPlaceErrorDescription,
                primaryActionLabel: l10n.eventPlaceTabAddress,
                onPrimaryAction: onEnterAddress,
                secondaryActionLabel: l10n.eventPlaceRetry,
                onSecondaryAction: () =>
                    bloc.add(const PlaceListEvent.started()),
              ),
              SuccessStateStatus() when state.places.isEmpty => KezinAnswerPage(
                status: KezinAnswerPageStatus.empty,
                title: l10n.eventPlaceEmptyTitle,
                description: l10n.eventPlaceEmptyDescription,
                primaryActionLabel: l10n.eventPlaceTabAddress,
                onPrimaryAction: onEnterAddress,
              ),
              SuccessStateStatus() => PlaceGroups(
                nature: nature,
                venues: venues,
                onOpen: onOpen,
              ),
              _ => const KezinSkeleton(type: KezinSkeletonType.card),
            },
          ],
        );
      },
    );
  }
}

/// The two groups of places, each with a heading.
class PlaceGroups extends StatelessWidget {
  const PlaceGroups({
    required this.nature,
    required this.venues,
    required this.onOpen,
    super.key,
  });

  final List<PlaceSummary> nature;
  final List<PlaceSummary> venues;
  final ValueChanged<PlaceSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing12,
      children: [
        if (nature.isNotEmpty)
          Text(
            l10n.eventPlaceGroupNature,
            style: context.kezinTextEmphasized.titleLarge,
          ),
        for (final place in nature)
          PlaceTile(place: place, onTap: () => onOpen(place)),
        if (venues.isNotEmpty)
          Text(
            l10n.eventPlaceGroupVenues,
            style: context.kezinTextEmphasized.titleLarge,
          ),
        for (final place in venues)
          PlaceTile(place: place, onTap: () => onOpen(place)),
      ],
    );
  }
}
