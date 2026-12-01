import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// The search panel before a query (BRQ-03 S4 step 1): the recent queries
/// (up to 10, each removable, "Clear history" at the end) and the popular
/// categories. The keyboard goes from the field through the rows and their
/// remove buttons to the footer action, then to the categories.
class SearchIdlePanel extends StatelessWidget {
  const SearchIdlePanel({
    required this.recents,
    required this.categories,
    required this.onRecentSelected,
    required this.onRecentRemoved,
    required this.onClearHistory,
    required this.onCategorySelected,
    super.key,
  });

  /// How many popular categories the panel offers.
  static const popularCount = 8;

  final List<String> recents;
  final List<CatalogCategory> categories;
  final ValueChanged<String> onRecentSelected;
  final ValueChanged<String> onRecentRemoved;
  final VoidCallback onClearHistory;
  final ValueChanged<CatalogCategory> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final popular = categories.take(popularCount).toList();
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        if (recents.isNotEmpty)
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
            onSelected: (result) => onRecentSelected(result.text),
            onRemove: (result) => onRecentRemoved(result.text),
            actionLabel: l10n.searchClearHistory,
            onAction: onClearHistory,
          ),
        if (popular.isNotEmpty) ...[
          const SizedBox(height: KezinSpacing.spacing24),
          Semantics(
            container: true,
            label: l10n.searchPopularTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing12,
              children: [
                Text(
                  l10n.searchPopularTitle,
                  style: context.kezinText.titleMedium,
                ),
                Wrap(
                  spacing: KezinSpacing.spacing8,
                  runSpacing: KezinSpacing.spacing8,
                  children: [
                    for (final category in popular)
                      KezinAssistChip(
                        label: category.name,
                        onPressed: () => onCategorySelected(category),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (recents.isEmpty && popular.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: KezinSpacing.spacing24),
            child: Text(
              l10n.searchHint,
              textAlign: TextAlign.center,
              style: context.kezinText.bodyMedium?.copyWith(
                color: context.kezinColors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
