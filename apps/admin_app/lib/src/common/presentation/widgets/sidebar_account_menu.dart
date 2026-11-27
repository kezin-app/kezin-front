import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The account row in the sidebar footer: a `KezinNavigationItem` with the
/// user's e-mail (or «Аккаунт») that opens the account `KezinMenu` above
/// it — titled with the e-mail — with log out (destructive, separated).
///
/// Icons: Logout has no Figma icon yet (deferred Figma request); log out
/// uses `Arrow Forward` (leaving).
class SidebarAccountMenu extends StatelessWidget {
  const SidebarAccountMenu({
    required this.compact,
    required this.onLogout,
    super.key,
    this.userEmail,
  });

  /// The sidebar is compact: the row shows its icon only.
  final bool compact;
  final VoidCallback onLogout;
  final String? userEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = userEmail?.trim();
    final hasEmail = email != null && email.isNotEmpty;
    return KezinNavigationItem(
      label: hasEmail ? email : l10n.account,
      icon: KezinIcons.person,
      selectedIcon: KezinIcons.person,
      selected: false,
      showLabel: !compact,
      onPressed: () => KezinMenu.show(
        context,
        title: hasEmail ? email : null,
        placement: KezinPopoverPlacement.top,
        items: [
          KezinMenuItem(
            label: l10n.logout,
            icon: KezinIcons.arrowForward,
            destructive: true,
            separated: true,
            onSelected: onLogout,
          ),
        ],
      ),
    );
  }
}
