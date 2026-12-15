import 'package:client_attendance/src/common/domain/entities/organizer_attendance_summary.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:client_attendance/src/features/event_qr/domain/entities/event_qr_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Loads the Organizer's QR screen (BRQ-06 S1 steps 1 and 3): the code and
/// the counter of checked-in people. The code is what the screen is for, so a
/// refusal of it is the result; a counter that cannot be read leaves the
/// screen with the code and no counter. Called again to update the counter.
@lazySingleton
class GetEventQrUseCase
    extends TrackedAttendanceUseCase<EventQrView, AttendanceEventParams> {
  GetEventQrUseCase(this._repository);

  final AttendanceRepository _repository;

  @override
  String get operation => 'get_qr';

  @override
  FutureEither<EventQrView> execute(AttendanceEventParams params) async {
    final code = await _repository.getQrCode(params.eventId);
    return code.fold<Future<Either<Failure, EventQrView>>>(
      (failure) async => Left(failure),
      (qr) async {
        final summary = await _repository.getSummary(params.eventId);
        return Right(
          EventQrView(
            code: qr,
            summary: summary.fold<OrganizerAttendanceSummary?>(
              (_) => null,
              (s) => s,
            ),
          ),
        );
      },
    );
  }
}
