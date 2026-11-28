import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_role.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// The staff session as other admin modules read it (BRQ-13 R11).
@LazySingleton(as: AdminStaffSessionContract)
class AdminStaffSessionReader implements AdminStaffSessionContract {
  AdminStaffSessionReader(this._sessionStore);

  final StaffSessionStore _sessionStore;

  @override
  AdminCurrentStaff? get currentStaff => _sessionStore.staff?.toContract();

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges =>
      _sessionStore.changes.map((staff) => staff?.toContract());
}

extension on StaffMember {
  AdminCurrentStaff toContract() => AdminCurrentStaff(
    userId: userId,
    email: email,
    displayName: displayName,
    role: switch (role) {
      StaffRole.superAdmin => AdminStaffRole.superAdmin,
      StaffRole.admin => AdminStaffRole.admin,
      StaffRole.moderator => AdminStaffRole.moderator,
      StaffRole.support => AdminStaffRole.support,
    },
  );
}
