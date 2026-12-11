import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «Фильтр по категории» of the place picker (BRQ-04 S7.1): "All" and the
/// event categories, one choice, in one scrolling row. The category of the
/// event comes first. While the categories are not known, the event's own
/// is offered as "Fits my category", so the filter is never hidden while it
/// narrows the list. Needs a [PlaceListBloc] above it.
class PlaceCategoryChips extends StatelessWidget {
  const PlaceCategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.watch<PlaceListBloc>();
    final eventCategory = bloc.params.categoryId;
    final selected = bloc.state.categoryId;
    final categories = bloc.state.categories;
    final known = categories.any((item) => item.id == eventCategory);
    void select(String? id) => bloc.add(PlaceListEvent.categorySelected(id));
    if (categories.isEmpty && eventCategory == null) {
      return const SizedBox.shrink();
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: KezinSpacing.spacing16),
      child: Row(
        spacing: KezinSpacing.spacing8,
        children: [
          KezinChoiceChip(
            label: l10n.eventPlaceAllCategories,
            selected: selected == null,
            onSelected: () => select(null),
          ),
          if (eventCategory != null && !known)
            KezinChoiceChip(
              label: l10n.eventPlaceFitsCategory,
              selected: selected == eventCategory,
              onSelected: () => select(eventCategory),
            ),
          for (final category in [
            ...categories.where((item) => item.id == eventCategory),
            ...categories.where((item) => item.id != eventCategory),
          ])
            KezinChoiceChip(
              label: category.name,
              selected: selected == category.id,
              onSelected: () => select(category.id),
            ),
        ],
      ),
    );
  }
}
