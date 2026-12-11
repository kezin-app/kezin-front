import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:shared/admin_navigation.dart';

extension AuthStaffIdentityMapper on api.AuthStaffIdentity {
  StaffMember toEntity() => StaffMember(
    userId: userId,
    email: email,
    displayName: displayName,
    role: switch (role) {
      api.StaffRole.superAdmin => AdminStaffRole.superAdmin,
      api.StaffRole.admin => AdminStaffRole.admin,
      api.StaffRole.moderator => AdminStaffRole.moderator,
      api.StaffRole.support => AdminStaffRole.support,
    },
    isEmergency: isEmergency,
  );
}
