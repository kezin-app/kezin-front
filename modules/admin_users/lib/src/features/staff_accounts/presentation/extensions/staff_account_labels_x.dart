import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:design_system/design_system.dart';
import 'package:shared/admin_navigation.dart';

extension StaffRoleLabelX on AdminStaffRole {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    AdminStaffRole.superAdmin => l10n.staffRoleSuperAdmin,
    AdminStaffRole.admin => l10n.staffRoleAdmin,
    AdminStaffRole.moderator => l10n.staffRoleModerator,
    AdminStaffRole.support => l10n.staffRoleSupport,
  };
}

extension StaffAccountStateLabelX on StaffAccountState {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    StaffAccountState.invited => l10n.staffStateInvited,
    StaffAccountState.active => l10n.staffStateActive,
    StaffAccountState.locked => l10n.staffStateLocked,
    StaffAccountState.disabled => l10n.staffStateDisabled,
  };

  KezinStatusTone get tone => switch (this) {
    StaffAccountState.invited => KezinStatusTone.info,
    StaffAccountState.active => KezinStatusTone.success,
    StaffAccountState.locked => KezinStatusTone.warning,
    StaffAccountState.disabled => KezinStatusTone.neutral,
  };
}
