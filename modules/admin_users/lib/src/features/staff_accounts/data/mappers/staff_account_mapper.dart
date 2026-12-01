import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:shared/admin_navigation.dart';

extension StaffRoleApiMapper on AdminStaffRole {
  StaffRole toApi() => switch (this) {
    AdminStaffRole.superAdmin => StaffRole.superAdmin,
    AdminStaffRole.admin => StaffRole.admin,
    AdminStaffRole.moderator => StaffRole.moderator,
    AdminStaffRole.support => StaffRole.support,
  };
}

extension StaffRoleEntityMapper on StaffRole {
  AdminStaffRole toEntity() => switch (this) {
    StaffRole.superAdmin => AdminStaffRole.superAdmin,
    StaffRole.admin => AdminStaffRole.admin,
    StaffRole.moderator => AdminStaffRole.moderator,
    StaffRole.support => AdminStaffRole.support,
  };
}

extension StaffAccountMapper on AdminStaffAccount {
  StaffAccount toEntity() => StaffAccount(
    userId: userId,
    displayName: displayName,
    email: email,
    role: role.toEntity(),
    isEmergency: isEmergency,
    state: switch (accountState) {
      AdminStaffAccountAccountState.invited => StaffAccountState.invited,
      AdminStaffAccountAccountState.active => StaffAccountState.active,
      AdminStaffAccountAccountState.locked => StaffAccountState.locked,
      AdminStaffAccountAccountState.disabled => StaffAccountState.disabled,
    },
    lastSignInAt: lastSignInAt,
    createdAt: createdAt,
  );
}

extension StaffSetupLinkMapper on AdminStaffSetupLinkResponse {
  StaffSetupLink toEntity() =>
      StaffSetupLink(url: setupUrl, expiresAt: expiresAt);
}
