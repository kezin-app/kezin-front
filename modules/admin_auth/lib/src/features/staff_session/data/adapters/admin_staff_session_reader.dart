import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// The staff session as other admin modules read it (BRQ-13 R11).
@LazySingleton(as: AdminStaffSessionContract)
class AdminStaffSessionReader implements AdminStaffSessionContract {
  AdminStaffSessionReader(this._sessionStore);

  final StaffSessionStore _sessionStore;

  @override
  AdminCurrentStaff? get currentStaff => _sessionStore.staff?.toCurrentStaff();

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges =>
      _sessionStore.changes.map((staff) => staff?.toCurrentStaff());
}
