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
  incidents({AdminStaffRole.superAdmin, AdminStaffRole.admin});

  const ComplianceEntry(this.roles);

  final Set<AdminStaffRole> roles;
}
