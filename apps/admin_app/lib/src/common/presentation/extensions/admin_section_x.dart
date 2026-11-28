import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:shared/admin_navigation.dart';

/// How the shell shows an [AdminSection]: its label and icons.
extension AdminSectionPresentationX on AdminSection {
  String label(AdminAppLocalizations l10n) => switch (this) {
    AdminSection.moderation => l10n.sectionModeration,
    AdminSection.users => l10n.sectionUsers,
    AdminSection.events => l10n.sectionEvents,
    AdminSection.places => l10n.sectionPlaces,
    AdminSection.metrics => l10n.sectionMetrics,
    AdminSection.compliance => l10n.sectionCompliance,
    AdminSection.incidents => l10n.sectionIncidents,
  };

  KezinIcons get icon => switch (this) {
    AdminSection.moderation => KezinIcons.warning,
    AdminSection.users => KezinIcons.person,
    AdminSection.events => KezinIcons.plansOutline,
    AdminSection.places => KezinIcons.mapPin,
    AdminSection.metrics => KezinIcons.chart,
    AdminSection.compliance => KezinIcons.text,
    AdminSection.incidents => KezinIcons.error,
  };

  KezinIcons get selectedIcon => switch (this) {
    AdminSection.events => KezinIcons.plansFilled,
    _ => icon,
  };
}

/// How the shell names an [AdminStaffRole].
extension AdminStaffRolePresentationX on AdminStaffRole {
  String label(AdminAppLocalizations l10n) => switch (this) {
    AdminStaffRole.superAdmin => l10n.roleSuperAdmin,
    AdminStaffRole.admin => l10n.roleAdmin,
    AdminStaffRole.moderator => l10n.roleModerator,
    AdminStaffRole.support => l10n.roleSupport,
  };
}
