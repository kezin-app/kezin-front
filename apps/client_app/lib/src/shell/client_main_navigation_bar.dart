import 'package:client_app/app/localization/client_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

/// The client main navigation (BRQ-01 R18): Feed · My events · ⊕ ·
/// Notifications · Profile. A count badge shows on My events (unread chat
/// messages, BRQ-08 R7) or Notifications (unread items, BRQ-10 R6) only for
/// a count above zero; null or 0 hides it.
class ClientMainNavigationBar extends StatelessWidget {
  const ClientMainNavigationBar({
    required this.selectedTab,
    required this.onTabSelected,
    required this.onCreate,
    this.myEventsBadgeCount,
    this.notificationsBadgeCount,
    super.key,
  });

  final ClientMainTab selectedTab;

  /// Called for every tap, also on the selected tab (re-tap).
  final ValueChanged<ClientMainTab> onTabSelected;

  /// ⊕: sign-in for a guest (BRQ-01 AC22), event creation later (Epic 105).
  final VoidCallback onCreate;

  final int? myEventsBadgeCount;
  final int? notificationsBadgeCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinBottomNavigation(
      selectedIndex: selectedTab.index,
      onSelected: (index) => onTabSelected(ClientMainTab.values[index]),
      createLabel: l10n.mainNavigationCreate,
      onCreate: onCreate,
      destinations: [
        for (final tab in ClientMainTab.values)
          switch (tab) {
            ClientMainTab.feed => KezinNavigationDestination(
              label: l10n.mainNavigationFeed,
              icon: KezinIcons.feedOutline,
              selectedIcon: KezinIcons.feedFilled,
            ),
            ClientMainTab.myEvents => KezinNavigationDestination(
              label: l10n.mainNavigationMyEvents,
              icon: KezinIcons.plansOutline,
              selectedIcon: KezinIcons.plansFilled,
              badge: switch (myEventsBadgeCount) {
                final int count when count > 0 => KezinBadge.count(count),
                _ => null,
              },
            ),
            ClientMainTab.notifications => KezinNavigationDestination(
              label: l10n.mainNavigationNotifications,
              icon: KezinIcons.bell,
              selectedIcon: KezinIcons.bell,
              badge: switch (notificationsBadgeCount) {
                final int count when count > 0 => KezinBadge.count(count),
                _ => null,
              },
            ),
            ClientMainTab.profile => KezinNavigationDestination(
              label: l10n.mainNavigationProfile,
              icon: KezinIcons.profileOutline,
              selectedIcon: KezinIcons.profileFilled,
            ),
          },
      ],
    );
  }
}
