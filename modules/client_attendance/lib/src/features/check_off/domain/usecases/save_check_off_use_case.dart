import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:client_attendance/src/features/check_off/domain/entities/roster_view.dart';
import 'package:client_attendance/src/features/check_off/domain/rules/check_off_change.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SaveCheckOffParams extends Equatable {
  const SaveCheckOffParams({
    required this.eventId,
    required this.current,
    required this.ticked,
  });

  final String eventId;

  /// The rows as the server has them.
  final RosterView current;

  /// The people ticked now.
  final Set<String> ticked;

  @override
  List<Object?> get props => [eventId, current, ticked];
}

/// «Готово» (BRQ-06 S2 step 2, S3 step 1, R3-R5, R11): sends what changed
/// since the server's rows, with the confirmation that an untick removes a
/// record made by a scan (the screen asked for it, AC13), and returns the
/// rows and counters after it. Nothing changed: nothing is sent. The
/// Organizer's locked row and rows that are not editable never change.
@lazySingleton
class SaveCheckOffUseCase
    extends TrackedAttendanceUseCase<RosterView, SaveCheckOffParams> {
  SaveCheckOffUseCase(this._repository);

  final AttendanceRepository _repository;

  @override
  String get operation => 'save_check_off';

  @override
  FutureEither<RosterView> execute(SaveCheckOffParams params) async {
    final change = diffCheckOff(params.current.items, params.ticked);
    if (change.isEmpty) return Right(params.current);
    final result = await _repository.submitCheckOff(
      params.eventId,
      markUserIds: change.mark,
      unmarkUserIds: change.unmark,
      confirmQrRemoval: change.removesQrRecord,
    );
    return result.map(
      (summary) => RosterView(
        items: applyCheckOff(params.current.items, change),
        summary: summary,
      ),
    );
  }
}
