import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/queue/data/models/queue_remote_request.dart';
import 'package:injectable/injectable.dart';

/// `admin_reports_list_queue`: answers with the page or throws what the
/// generated client throws (a `DioException`).
abstract class QueueRemoteDataSource {
  Future<AdminReportQueueItemPageResponse> listQueue(
    QueueRemoteRequest request,
  );
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(as: QueueRemoteDataSource, env: [AdminBackend.realEnvironment])
class QueueRemoteDataSourceImpl implements QueueRemoteDataSource {
  QueueRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminReportQueueItemPageResponse> listQueue(
    QueueRemoteRequest request,
  ) => _api.adminReports.adminReportsListQueue(
    pageNumber: request.pageNumber,
    limit: request.limit,
    sortKey: request.sortKey,
    sortingMethod: request.sortingMethod,
    itemKind: request.itemKind,
    caseKind: request.caseKind,
    severity: request.severity,
    status: request.status,
    assigneeStaffId: request.assigneeStaffId,
    unassigned: request.unassigned,
    overdueOnly: request.overdueOnly,
  );
}
