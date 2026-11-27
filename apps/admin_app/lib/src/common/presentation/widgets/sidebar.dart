import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar_account_menu.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The admin navigation: `KezinSidebar` with the app's sections and the
/// account menu in its footer. Compact below 1200 unless the user chose a
/// layout with the collapse / expand button.
class Sidebar extends StatelessWidget {
  const Sidebar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.onCollapsedChanged,
    required this.onLogout,
    super.key,
    this.collapsed,
    this.userEmail,
  });

  final List<KezinNavigationDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final bool? collapsed;
  final ValueChanged<bool> onCollapsedChanged;
  final VoidCallback onLogout;
  final String? userEmail;

  @override
  Widget build(BuildContext context) => KezinSidebar(
    destinations: destinations,
    selectedIndex: selectedIndex,
    onSelected: onSelected,
    brand: context.l10n.adminAppTitle,
    collapsed: collapsed,
    onCollapsedChanged: onCollapsedChanged,
    semanticLabel: context.l10n.adminNavigation,
    footerBuilder: (context, compact) => SidebarAccountMenu(
      compact: compact,
      userEmail: userEmail,
      onLogout: onLogout,
    ),
  );
}
