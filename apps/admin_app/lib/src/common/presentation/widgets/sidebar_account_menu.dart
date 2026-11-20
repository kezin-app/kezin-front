import 'package:admin_app/src/common/admin_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The account row in the sidebar footer: a `KezinNavigationItem` with the
/// user's avatar and name (or e-mail, or «Аккаунт») that opens the account
/// `KezinMenu` above it — titled with the name and e-mail — with edit
/// profile, notifications, preferences, devices and log out (destructive,
/// separated).
///
/// Icons: Logout and Devices have no Figma icon yet (deferred Figma
/// request); log out uses `Arrow Forward` (leaving) and devices `Settings`,
/// preferences `Visibility` (theme and language).
class SidebarAccountMenu extends StatelessWidget {
  const SidebarAccountMenu({
    required this.compact,
    required this.baseUrl,
    required this.onLogout,
    required this.onEditProfileTapped,
    required this.onNotificationsTapped,
    required this.onPreferencesTapped,
    required this.onDevicesTapped,
    super.key,
    this.userEmail,
    this.userFullName,
    this.userAvatarUrl,
  });

  /// The sidebar is compact: the row shows its avatar only.
  final bool compact;
  final String baseUrl;
  final VoidCallback onLogout;
  final VoidCallback onEditProfileTapped;
  final VoidCallback onNotificationsTapped;
  final VoidCallback onPreferencesTapped;
  final VoidCallback onDevicesTapped;
  final String? userEmail;
  final String? userFullName;
  final String? userAvatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = userFullName?.trim();
    final email = userEmail?.trim();
    final hasName = name != null && name.isNotEmpty;
    final hasEmail = email != null && email.isNotEmpty;
    final decode = mediaDecodeSize(context, KezinAvatarSize.small.dimension);
    return KezinNavigationItem(
      label: hasName
          ? name
          : hasEmail
          ? email
          : l10n.account,
      icon: KezinIcons.person,
      selectedIcon: KezinIcons.person,
      selected: false,
      showLabel: !compact,
      leading: KezinAvatar(
        size: KezinAvatarSize.small,
        name: userFullName,
        image: resolveMediaImage(
          userAvatarUrl,
          baseUrl: baseUrl,
          maxWidth: decode,
          maxHeight: decode,
        ),
        excludeFromSemantics: true,
      ),
      onPressed: () => KezinMenu.show(
        context,
        title: hasName && hasEmail
            ? l10n.accountMenuTitle(name, email)
            : hasName
            ? name
            : email,
        placement: KezinPopoverPlacement.top,
        items: [
          KezinMenuItem(
            label: l10n.editProfile,
            icon: KezinIcons.pencil,
            onSelected: onEditProfileTapped,
          ),
          KezinMenuItem(
            label: l10n.notifications,
            icon: KezinIcons.bell,
            onSelected: onNotificationsTapped,
          ),
          KezinMenuItem(
            label: l10n.preferences,
            icon: KezinIcons.visibility,
            onSelected: onPreferencesTapped,
          ),
          KezinMenuItem(
            label: l10n.devices,
            icon: KezinIcons.settings,
            onSelected: onDevicesTapped,
          ),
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
