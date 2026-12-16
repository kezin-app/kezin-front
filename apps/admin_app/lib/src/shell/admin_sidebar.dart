import 'package:admin_app/app/localization/admin_app_localization_x.dart';
import 'package:admin_app/src/shell/admin_section_x.dart';
import 'package:admin_app/src/shell/sidebar_account_menu.dart';
import 'package:brand/brand_config.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The admin navigation: `KezinSidebar` with the sections the role can
/// use, a count badge on a section that has one, and the account menu in
/// its footer. Compact below 1200 unless the user chose a layout with the
/// collapse / expand button.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    required this.sections,
    required this.badges,
    required this.onSectionSelected,
    required this.onCollapsedChanged,
    required this.onSignOut,
    super.key,
    this.selected,
    this.collapsed,
    this.staff,
  });

  /// The sections of the role, in navigation order.
  final List<AdminSection> sections;

  /// The open section; null on the home or for a section the role cannot
  /// use.
  final AdminSection? selected;
  final AdminSectionBadges badges;
  final ValueChanged<AdminSection> onSectionSelected;
  final bool? collapsed;
  final ValueChanged<bool> onCollapsedChanged;
  final VoidCallback onSignOut;
  final AdminCurrentStaff? staff;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: badges.changes,
    builder: (context, _) {
      if (sections.isEmpty) return const SizedBox.shrink();
      final l10n = context.l10n;
      final selected = this.selected;
      final index = selected == null ? -1 : sections.indexOf(selected);
      // KezinPageLayout makes its navigation slot the landmark; it gets the
      // name here, so the sidebar is not a second one.
      return Semantics(
        label: l10n.adminNavigation,
        child: KezinSidebar(
          landmark: false,
          destinations: [
            for (final section in sections)
              KezinNavigationDestination(
                label: section.label(l10n),
                icon: section.icon,
                selectedIcon: section.selectedIcon,
                badge: switch (badges.countOf(section)) {
                  final count? => KezinBadge.count(
                    count,
                    semanticLabel: l10n.sidebarBadgeLabel(count),
                  ),
                  null => null,
                },
              ),
          ],
          selectedIndex: index < 0 ? null : index,
          onSelected: (i) => onSectionSelected(sections[i]),
          brand: l10n.adminAppTitle(BrandConfig.appName),
          collapsed: collapsed,
          onCollapsedChanged: onCollapsedChanged,
          footerBuilder: (context, compact) => SidebarAccountMenu(
            compact: compact,
            staff: staff,
            onSignOut: onSignOut,
          ),
        ),
      );
    },
  );
}
