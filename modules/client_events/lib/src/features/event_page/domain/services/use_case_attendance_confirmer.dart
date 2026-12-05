import 'package:client_events/src/features/event_page/domain/usecases/confirm_attendance_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// "I'm coming" for other modules (the N6 push action, Story 110.3): the
/// same confirmation as the event page, counted the same way.
@LazySingleton(as: AttendanceConfirmer)
class UseCaseAttendanceConfirmer implements AttendanceConfirmer {
  UseCaseAttendanceConfirmer(this._confirm);

  final ConfirmAttendanceUseCase _confirm;

  @override
  Future<bool> confirm(String eventId) async =>
      (await _confirm(EventIdParams(eventId))).isRight();
}
