import 'package:client_attendance/src/common/domain/entities/roster_item.dart';
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart';
import 'package:client_attendance/src/common/domain/usecases/tracked_attendance_use_case.dart';
import 'package:client_attendance/src/features/check_off/domain/entities/roster_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Loads «Кто был» (BRQ-06 S2 step 1): all pages of rows and the counters.
/// The screen needs both, so the first failure is the result.
@lazySingleton
class LoadRosterUseCase
    extends TrackedAttendanceUseCase<RosterView, AttendanceEventParams> {
  LoadRosterUseCase(this._repository);

  /// Rows per request.
  static const int pageSize = 100;

  /// A guard against a server that never ends the list.
  static const int maxPages = 20;

  final AttendanceRepository _repository;

  @override
  String get operation => 'load_roster';

  @override
  FutureEither<RosterView> execute(AttendanceEventParams params) async {
    final items = <RosterItem>[];
    for (var page = 1; page <= maxPages; page++) {
      final result = await _repository.listRoster(
        params.eventId,
        page: page,
        limit: pageSize,
      );
      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      if (failure != null) return Left(failure);
      final loaded = result.getOrElse(
        () => const RosterPage(items: [], hasNext: false),
      );
      items.addAll(loaded.items);
      if (!loaded.hasNext) break;
    }
    final summary = await _repository.getSummary(params.eventId);
    return summary.map((summary) => RosterView(items: items, summary: summary));
  }
}
