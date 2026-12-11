import 'dart:async';

import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/active_filter_chips_row.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_sheet.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/filter_failure_listener.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The row above the search results (BRQ-03 S4 step 3): the "Filters" chip
/// with the number of active filters opens the filter sheet; the active
/// filters follow as removable chips.
class SearchFilterRow extends StatelessWidget {
  const SearchFilterRow({required this.createPanel, super.key});

  /// Builds the bloc of the filter sheet.
  final FilterPanelBloc Function() createPanel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = context.select<FeedFiltersBloc, int>(
      (bloc) => bloc.state.filters.activeCount,
    );
    return FilterFailureListener(
      child: ActiveFilterChipsRow(
        padding: const EdgeInsets.symmetric(
          horizontal: KezinSpacing.spacing16,
        ),
        leading: KezinAssistChip(
          icon: KezinIcons.filter,
          label: count == 0
              ? l10n.filtersButton
              : l10n.filtersButtonCount(count),
          onPressed: () => unawaited(
            FeedFilterSheet.openAndApply(context, create: createPanel),
          ),
        ),
      ),
    );
  }
}
