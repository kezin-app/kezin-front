import 'package:admin_api/admin_api.dart';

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

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the attendances backend does not serve the staff operations, so
/// `FakeAttendanceRemoteDataSource` serves [AttendanceRemoteDataSource].
/// When the backend exists, register this one
/// (`@Singleton(as: AttendanceRemoteDataSource)`) and drop the fake.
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
