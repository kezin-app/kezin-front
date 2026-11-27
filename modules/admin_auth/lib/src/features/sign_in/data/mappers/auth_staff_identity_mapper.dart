import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_role.dart';

extension AuthStaffIdentityMapper on api.AuthStaffIdentity {
  StaffMember toEntity() => StaffMember(
    userId: userId,
    email: email,
    displayName: displayName,
    role: switch (role) {
      api.StaffRole.superAdmin => StaffRole.superAdmin,
      api.StaffRole.admin => StaffRole.admin,
      api.StaffRole.moderator => StaffRole.moderator,
      api.StaffRole.support => StaffRole.support,
    },
    isEmergency: isEmergency,
  );
}
