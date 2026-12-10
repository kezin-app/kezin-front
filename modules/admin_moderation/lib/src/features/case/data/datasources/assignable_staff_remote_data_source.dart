import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_list_assignable_staff`: the enabled staff a case can be
/// assigned to (moderator, admin, super admin), or throws what the generated
/// client throws (a `DioException`).
abstract class AssignableStaffRemoteDataSource {
  Future<List<ReportStaffRef>> listAssignableStaff();
}

/// The data source on the generated `/v1/admin` client.
@LazySingleton(as: AssignableStaffRemoteDataSource)
class AssignableStaffRemoteDataSourceImpl
    implements AssignableStaffRemoteDataSource {
  AssignableStaffRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<List<ReportStaffRef>> listAssignableStaff() async {
    final response = await _api.adminReports.adminReportsListAssignableStaff();
    return [
      for (final item in response.items)
        ReportStaffRef(userId: item.staffId, displayName: item.displayName),
    ];
  }
}
