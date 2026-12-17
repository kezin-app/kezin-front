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
  };

  DsIcons get icon => switch (this) {
    AdminSection.moderation => DsIcons.warning,
    AdminSection.users => DsIcons.person,
    AdminSection.events => DsIcons.plansOutline,
    AdminSection.places => DsIcons.mapPin,
    AdminSection.metrics => DsIcons.chart,
    AdminSection.compliance => DsIcons.settings,
  };

  DsIcons get selectedIcon => switch (this) {
    AdminSection.events => DsIcons.plansFilled,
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
