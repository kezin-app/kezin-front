import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:admin_analytics/src/common/presentation/widgets/analytics_section_tabs.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// The head of every screen of the metrics section: the title and what the
/// screen shows, a refresh action, the tabs of the section and an optional
/// [note] (for example when the figures were recalculated).
class AnalyticsPageHeader extends StatelessWidget {
  const AnalyticsPageHeader({
    required this.title,
    required this.description,
    required this.tab,
    required this.showUserCounts,
    required this.onRefresh,
    this.refreshing = false,
    this.note,
    super.key,
  });

  final String title;
  final String description;
  final AnalyticsTab tab;
  final bool showUserCounts;
  final VoidCallback onRefresh;
  final bool refreshing;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final note = this.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing16,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KezinSpacing.spacing4,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    description,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (note != null)
                    Text(
                      note,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            KezinButton(
              label: l10n.analyticsRefresh,
              type: KezinButtonType.text,
              expand: false,
              loading: refreshing,
              onPressed: refreshing ? null : onRefresh,
            ),
          ],
        ),
        AnalyticsSectionTabs(selected: tab, showUserCounts: showUserCounts),
      ],
    );
  }
}
