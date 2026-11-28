import 'package:admin_auth/admin_auth.dart' as auth;
import 'package:shared/admin_navigation.dart';

/// The role of the signed-in staff member as the shell's navigation
/// contracts know it.
extension StaffRoleNavigationX on auth.StaffRole {
  AdminStaffRole get navigationRole => switch (this) {
    auth.StaffRole.superAdmin => AdminStaffRole.superAdmin,
    auth.StaffRole.admin => AdminStaffRole.admin,
    auth.StaffRole.moderator => AdminStaffRole.moderator,
    auth.StaffRole.support => AdminStaffRole.support,
  };
}
