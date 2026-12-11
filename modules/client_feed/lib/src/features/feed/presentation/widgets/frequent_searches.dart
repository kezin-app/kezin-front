import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The frequent queries of the search panel (BRQ-03 S4 step 1): a fixed list
/// in the language of the app, since analytics holds no query text (BRQ-14
/// S4). Each is a word or a place that event titles and
/// descriptions use; a tap searches it as if it was typed.
class FrequentSearches extends StatelessWidget {
  const FrequentSearches({required this.onSelected, super.key});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final queries = [
      l10n.searchFrequentKokZhailau,
      l10n.searchFrequentMedeu,
      l10n.searchFrequentHike,
      l10n.searchFrequentVolleyball,
      l10n.searchFrequentBoardGames,
      l10n.searchFrequentRun,
      l10n.searchFrequentYoga,
      l10n.searchFrequentEnglish,
    ];
    return Semantics(
      container: true,
      label: l10n.searchFrequentTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing12,
        children: [
          Text(l10n.searchFrequentTitle, style: context.kezinText.titleMedium),
          Wrap(
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing8,
            children: [
              for (final query in queries)
                KezinAssistChip(
                  label: query,
                  onPressed: () => onSelected(query),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
