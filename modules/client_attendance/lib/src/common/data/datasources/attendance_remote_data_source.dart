import 'package:client_attendance/src/common/attendance/data/api/kezin_attendance_api.dart';
import 'package:injectable/injectable.dart';

/// The `attendances_*` operations of the generated `/v1` client.
abstract interface class AttendanceRemoteDataSource {
  Future<AttendanceQrCodeResponse> getQrCode(String eventId);

  Future<AttendanceSummaryResponse> getSummary(String eventId);
}

@Singleton(as: AttendanceRemoteDataSource)
class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  AttendanceRemoteDataSourceImpl(this._api);

  final KezinAttendanceApi _api;

  @override
  Future<AttendanceQrCodeResponse> getQrCode(String eventId) =>
      _api.attendances.attendancesGetQrCode(eventId: eventId);

  @override
  Future<AttendanceSummaryResponse> getSummary(String eventId) =>
      _api.attendances.attendancesGetSummary(eventId: eventId);
}
