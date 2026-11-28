import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:injectable/injectable.dart';

/// The staff a case can be assigned to (moderator, admin, super admin).
///
/// The contract has no operation a moderator can call to list them
/// (`admin_users_list_staff_accounts` is for the super admin only), so
/// this has no implementation on the generated client: the registered
/// [FakeAssignableStaffRemoteDataSource] serves a seeded list until the
/// architect adds one (open question in `deferred-work.md`).
abstract class AssignableStaffRemoteDataSource {
  Future<List<ReportStaffRef>> listAssignableStaff();
}

/// The seeded staff, with the ids of the fake sign-in accounts so "assign
/// to me" and "assign to" agree with who is signed in.
@Singleton(as: AssignableStaffRemoteDataSource)
class FakeAssignableStaffRemoteDataSource
    implements AssignableStaffRemoteDataSource {
  @override
  Future<List<ReportStaffRef>> listAssignableStaff() async => const [
    ReportStaffRef(userId: 'fake-staff-moderator', displayName: 'Moderator'),
    ReportStaffRef(userId: 'fake-staff-admin', displayName: 'Admin'),
    ReportStaffRef(
      userId: 'fake-staff-super_admin',
      displayName: 'Super admin',
    ),
  ];
}
