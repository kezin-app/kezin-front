import 'dart:async';

import 'package:client_feed/src/common/filters/presentation/blocs/feed_filters/feed_filters_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_options/filter_options_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/blocs/filter_panel/filter_panel_bloc.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/active_filter_chips_row.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/feed_filter_sheet.dart';
import 'package:client_feed/src/common/filters/presentation/widgets/filter_failure_listener.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The filter icon button with the number of active filters as a badge, next
/// to [field] (the search bar), and the active filters as removable chips
/// below (BRQ-03 S3 step 3). Needs a [FeedFiltersBloc] and a
/// [FilterOptionsBloc] above it. A failed save shows a snackbar.
class FeedFilterBar extends StatelessWidget {
  const FeedFilterBar({
    required this.createPanel,
    required this.field,
    super.key,
  });

  /// The search bar the filter button sits beside.
  final Widget field;

  /// Builds the bloc of the filter sheet.
  final FilterPanelBloc Function() createPanel;

  @override
  Widget build(BuildContext context) {
    final count = context.select<FeedFiltersBloc, int>(
      (bloc) => bloc.state.filters.activeCount,
    );
    return FilterFailureListener(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing8,
        children: [
          Row(
            spacing: KezinSpacing.spacing8,
            children: [
              Expanded(child: field),
              _FilterButton(
                count: count,
                onPressed: () => unawaited(
                  FeedFilterSheet.openAndApply(context, create: createPanel),
                ),
              ),
            ],
          ),
          if (count > 0) const ActiveFilterChipsRow(),
        ],
      ),
    );
  }
}

/// The icon button: filled with the count badge while filters are active,
/// plain otherwise.
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        KezinIconButton(
          icon: KezinIcons.filter,
          semanticLabel: count == 0
              ? l10n.filtersButton
              : l10n.filtersButtonCount(count),
          type: count == 0 ? KezinButtonType.text : KezinButtonType.primary,
          onPressed: onPressed,
        ),
        if (count > 0)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: ExcludeSemantics(
              child: KezinBadge.count(count, tone: KezinBadgeTone.neutral),
            ),
          ),
      ],
    );
  }
}
