import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// `admin_attendances_get_event_attendance` and
/// `admin_attendances_create_correction`: answers with the generated
/// client's types or throws what it throws (a `DioException`).
abstract class AttendanceRemoteDataSource {
  Future<AdminAttendanceResponse> get(String eventId);

  Future<AdminAttendanceResponse> createCorrection({
    required String eventId,
    required AdminAttendanceCorrectionRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Registered for
/// `AdminBackend.realEnvironment`; the seeded fake serves the same interface
/// for `AdminBackend.fakeEnvironment` (`USE_FAKE_BACKEND=true`).
@LazySingleton(
  as: AttendanceRemoteDataSource,
  env: [AdminBackend.realEnvironment],
)
class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  AttendanceRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAttendanceResponse> get(String eventId) => _api.adminAttendances
      .adminAttendancesGetEventAttendance(eventId: eventId);

  @override
  Future<AdminAttendanceResponse> createCorrection({
    required String eventId,
    required AdminAttendanceCorrectionRequest body,
  }) => _api.adminAttendances.adminAttendancesCreateCorrection(
    eventId: eventId,
    body: body,
  );
}
