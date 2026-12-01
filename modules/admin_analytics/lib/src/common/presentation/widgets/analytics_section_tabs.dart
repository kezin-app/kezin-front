import 'dart:async';

import 'package:admin_analytics/src/common/config/router/admin_analytics_router.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The screens of the metrics section, as the tabs above each of them.
enum AnalyticsTab { metrics, funnel, userCounts }

/// The tabs of the metrics section: "Metrics", "Funnel" and, for Admins,
/// "Users from Kazakhstan" (BRQ-13 4.2, R11). Selecting a tab shows its
/// screen in place of the current one.
class AnalyticsSectionTabs extends StatelessWidget {
  const AnalyticsSectionTabs({
    required this.selected,
    required this.showUserCounts,
    super.key,
  });

  final AnalyticsTab selected;
  final bool showUserCounts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = [
      AnalyticsTab.metrics,
      AnalyticsTab.funnel,
      if (showUserCounts) AnalyticsTab.userCounts,
    ];
    if (tabs.length < 2) return const SizedBox.shrink();
    return KezinTabs(
      semanticLabel: l10n.analyticsTabsLabel,
      tabs: [
        for (final tab in tabs)
          KezinTab(
            label: switch (tab) {
              AnalyticsTab.metrics => l10n.analyticsTabMetrics,
              AnalyticsTab.funnel => l10n.analyticsTabFunnel,
              AnalyticsTab.userCounts => l10n.analyticsTabUserCounts,
            },
          ),
      ],
      selectedIndex: tabs.indexOf(selected).clamp(0, tabs.length - 1),
      onChanged: (index) {
        final tab = tabs[index];
        if (tab == selected) return;
        unawaited(
          context.router.replaceAll([
            switch (tab) {
              AnalyticsTab.metrics => const AdminMetricsRoute(),
              AnalyticsTab.funnel => const AdminFunnelRoute(),
              AnalyticsTab.userCounts => const AdminUserCountsRoute(),
            },
          ]),
        );
      },
    );
  }
}
