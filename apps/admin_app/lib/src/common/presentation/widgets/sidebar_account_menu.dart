import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:admin_app/src/common/presentation/extensions/admin_section_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

/// The account row in the sidebar footer (UX-DR2): a `KezinNavigationItem`
/// with the staff member's name that opens `KezinAccountMenu` in a
/// `KezinPopover` above it, with the name, the e-mail and the role from
/// `/v1/admin/auth/me` and Sign out. Sign out closes the popover and asks
/// [onSignOut], which confirms in a dialog.
class SidebarAccountMenu extends StatelessWidget {
  const SidebarAccountMenu({
    required this.compact,
    required this.onSignOut,
    super.key,
    this.staff,
  });

  /// The sidebar is compact: the row shows its icon only.
  final bool compact;
  final VoidCallback onSignOut;

  /// The signed-in staff member; null shows a plain "Account" row.
  final AdminCurrentStaff? staff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final staff = this.staff;
    final name = _name(staff) ?? l10n.account;
    return Semantics(
      hint: l10n.accountMenuSemanticLabel,
      child: KezinNavigationItem(
        label: name,
        icon: KezinIcons.person,
        selectedIcon: KezinIcons.person,
        selected: false,
        showLabel: !compact,
        onPressed: staff == null
            ? null
            : () => KezinPopover.show<void>(
                context,
                placement: KezinPopoverPlacement.top,
                builder: (popoverContext) => KezinAccountMenu.signedIn(
                  name: name,
                  detail: '${staff.email}\n${staff.role.label(l10n)}',
                  items: const [],
                  signOutLabel: l10n.logout,
                  onSignOut: () {
                    Navigator.of(popoverContext, rootNavigator: true).pop();
                    onSignOut();
                  },
                ),
              ),
      ),
    );
  }

  static String? _name(AdminCurrentStaff? staff) {
    if (staff == null) return null;
    final name = staff.displayName.trim();
    if (name.isNotEmpty) return name;
    final email = staff.email.trim();
    return email.isEmpty ? null : email;
  }
}
