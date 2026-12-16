import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// No event matches the query (BRQ-03 A4): "Clear search", and "Reset
/// filters" while filters are active.
class SearchEmptyState extends StatelessWidget {
  const SearchEmptyState({
    required this.onClearSearch,
    this.onResetFilters,
    super.key,
  });

  final VoidCallback onClearSearch;

  /// Null when no filter is active.
  final VoidCallback? onResetFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onResetFilters = this.onResetFilters;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: KezinStateView(
              illustration: StatusIllustration.empty,
              title: l10n.searchEmptyTitle,
              description: onResetFilters == null
                  ? l10n.searchEmptyDescription
                  : l10n.searchEmptyFilteredDescription,
              actionLabel: l10n.searchClear,
              onAction: onClearSearch,
            ),
          ),
        ),
        if (onResetFilters != null)
          Padding(
            padding: const EdgeInsets.all(KezinSpacing.spacing16),
            child: KezinButton(
              label: l10n.feedFiltersReset,
              type: KezinButtonType.outlined,
              onPressed: onResetFilters,
            ),
          ),
      ],
    );
  }
}
