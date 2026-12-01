import 'package:shared/admin_navigation.dart';

/// A screen of the compliance section and the roles that see it (BRQ-13 4.2;
/// Q-AUDITS-1, Q-ADMIN-SUPPORT-1). The server stays the authority: a `403`
/// from a screen is shown as a normal state.
enum ComplianceEntry {
  /// The staff action log (Story 207.1).
  actionLog({
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
  }),

  /// The access log (Story 207.1).
  accessLog({AdminStaffRole.superAdmin, AdminStaffRole.admin}),

  /// The security incidents (Story 208.1).
  incidents({AdminStaffRole.superAdmin, AdminStaffRole.admin}),

  /// The legal document versions (Story 207.2); read by every role.
  legalDocuments({
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  }),

  /// The app versions and the map configuration (Story 207.3); read by
  /// every role.
  appConfig({
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  }),

  /// The server parameters and the working-day calendar (Story 207.4); read
  /// by every role.
  serverConfig({
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
    AdminStaffRole.support,
  });

  const ComplianceEntry(this.roles);

  final Set<AdminStaffRole> roles;
}
