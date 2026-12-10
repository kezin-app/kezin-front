import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/presentation/blocs/feed_mode/feed_mode_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The category chips of the feed (BRQ-03 S1 step 6, AC14): one row, single
/// choice. The first chip ("For you" for a signed-in user, "All" for a
/// guest) is selected while no interest is filtered and is absent in the
/// non-personalized feed. A category chip filters by that interest (the
/// Interests filter of S3); tapping the selected chip clears it. With
/// several interests chosen in the sheet no chip is selected. Needs a
/// [FeedFiltersBloc], a [FilterOptionsBloc] and a [FeedModeBloc] above it.
class FeedCategoryChips extends StatelessWidget {
  const FeedCategoryChips({required this.signedIn, super.key});

  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filters = context.watch<FeedFiltersBloc>().state.filters;
    final categories =
        context.watch<FilterOptionsBloc>().state.options?.categories ??
        const [];
    final nonPersonalized = context.select<FeedModeBloc, bool>(
      (bloc) => bloc.state.mode == FeedMode.nonPersonalized,
    );
    void apply(List<String> categoryIds) => context.read<FeedFiltersBloc>().add(
      FeedFiltersEvent.applied(filters.copyWith(categoryIds: categoryIds)),
    );
    if (categories.isEmpty && nonPersonalized) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: KezinSpacing.spacing8,
        children: [
          if (!nonPersonalized)
            KezinFilterChip(
              label: signedIn ? l10n.feedChipForYou : l10n.feedChipAll,
              selected: filters.categoryIds.isEmpty,
              onSelected: (_) => apply(const []),
            ),
          for (final category in categories)
            KezinFilterChip(
              label: category.name,
              selected:
                  filters.categoryIds.length == 1 &&
                  filters.categoryIds.first == category.id,
              onSelected: (selected) =>
                  apply(selected ? [category.id] : const []),
            ),
        ],
      ),
    );
  }
}
