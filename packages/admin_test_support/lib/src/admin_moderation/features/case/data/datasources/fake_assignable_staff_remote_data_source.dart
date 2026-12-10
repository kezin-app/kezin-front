// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/features/case/data/datasources/assignable_staff_remote_data_source.dart';

/// The seeded staff a case can be assigned to, with the ids of the fake
/// sign-in accounts so "assign to me" and "assign to" agree with who is
/// signed in.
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
