import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/feed/presentation/widgets/frequent_searches.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The search panel before a query (BRQ-03 S4 step 1): the recent queries
/// (up to 10, each removable, "Clear history" at the end) and the frequent
/// ones. The keyboard goes from the field through the rows and their remove
/// buttons to the footer action, then to the frequent queries.
class SearchIdlePanel extends StatelessWidget {
  const SearchIdlePanel({
    required this.recents,
    required this.onSelected,
    required this.onRecentRemoved,
    required this.onClearHistory,
    super.key,
  });

  final List<String> recents;

  /// A recent or a frequent query was tapped.
  final ValueChanged<String> onSelected;
  final ValueChanged<String> onRecentRemoved;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        KezinSpacing.spacing16,
        KezinSpacing.spacing8,
        KezinSpacing.spacing16,
        KezinSpacing.spacing16,
      ),
      children: [
        if (recents.isNotEmpty) ...[
          KezinSearchQuickResults(
            content: KezinSearchResultsContent.recent,
            header: l10n.searchRecentTitle,
            results: [
              for (final query in recents)
                KezinSearchResult(
                  text: query,
                  icon: KezinIcons.clock,
                  value: query,
                ),
            ],
            onSelected: (result) => onSelected(result.text),
            onRemove: (result) => onRecentRemoved(result.text),
            actionLabel: l10n.searchClearHistory,
            onAction: onClearHistory,
          ),
          const SizedBox(height: KezinSpacing.spacing24),
        ],
        FrequentSearches(onSelected: onSelected),
      ],
    );
  }
}
