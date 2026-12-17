import 'package:client_attendance/src/common/attendance/data/api/attendance_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated attendance client on the API client that sends the bearer
/// token: every operation belongs to a signed-in user.
@module
abstract class AttendanceApiModule {
  @lazySingleton
  AttendanceApi attendanceApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(AttendanceApi.new);
}
