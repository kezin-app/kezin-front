import 'package:admin_analytics/src/common/config/constants/admin_analytics_navigation_paths.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The screens of the metrics section, in the order of its navigation.
enum AnalyticsScreen { metrics, funnel, userCounts }

/// What the three screens of the metrics section put in the shared page
/// header: the Refresh action and the links "Metrics", "Funnel" and, for
/// Admins, "Users from Kazakhstan" (BRQ-13 4.2, R11).
class AnalyticsSectionHeader extends StatelessWidget {
  const AnalyticsSectionHeader({
    required this.title,
    required this.description,
    required this.screen,
    required this.showUserCounts,
    required this.onRefresh,
    this.refreshing = false,
    this.note,
    super.key,
  });

  final String title;
  final String description;

  /// The screen shown.
  final AnalyticsScreen screen;
  final bool showUserCounts;
  final VoidCallback onRefresh;
  final bool refreshing;

  /// For example when the figures were recalculated.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final screens = [
      AnalyticsScreen.metrics,
      AnalyticsScreen.funnel,
      if (showUserCounts) AnalyticsScreen.userCounts,
    ];
    return KezinAdminPageHeader(
      title: title,
      description: description,
      note: note,
      actions: [
        KezinButton(
          label: l10n.analyticsRefresh,
          type: KezinButtonType.text,
          expand: false,
          loading: refreshing,
          onPressed: refreshing ? null : onRefresh,
        ),
      ],
      navigation: KezinSectionNavigation(
        semanticLabel: l10n.analyticsTabsLabel,
        selectedIndex: screens.indexOf(screen).clamp(0, screens.length - 1),
        links: [
          for (final target in screens)
            KezinSectionLink(
              label: switch (target) {
                AnalyticsScreen.metrics => l10n.analyticsTabMetrics,
                AnalyticsScreen.funnel => l10n.analyticsTabFunnel,
                AnalyticsScreen.userCounts => l10n.analyticsTabUserCounts,
              },
              onPressed: () => context.switchAdminScreen(
                switch (target) {
                  AnalyticsScreen.metrics =>
                    AdminAnalyticsNavigationPaths.metrics,
                  AnalyticsScreen.funnel =>
                    AdminAnalyticsNavigationPaths.funnel,
                  AnalyticsScreen.userCounts => AdminAnalyticsPaths.userCounts,
                },
              ),
            ),
        ],
      ),
    );
  }
}
