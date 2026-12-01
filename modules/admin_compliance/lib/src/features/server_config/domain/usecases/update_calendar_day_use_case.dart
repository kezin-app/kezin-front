import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/compliance_guard.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/domain/repositories/server_config_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Marks a day as working or non-working (BRQ-13 R2, AC2, AC11; D-29). Super
/// admin and admin only. A note longer than 200 characters is refused before
/// any request as `VALIDATION_ERROR`. The change applies to deadlines the
/// server computes after it; stored deadlines are not recomputed, and the
/// client computes none.
@lazySingleton
class UpdateCalendarDayUseCase extends UseCase<CalendarDay, CalendarDayEdit> {
  UpdateCalendarDayUseCase(this._repository, this._session);

  final ServerConfigRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<CalendarDay> call(CalendarDayEdit params) async {
    final source = '$runtimeType.call';
    final denied = ComplianceGuard.check(_session, source);
    if (denied != null) return Left(denied);
    final note = LogFilterRules.text(params.note);
    if (note != null && note.length > ServerConfigRules.noteMaxLength) {
      return Left(LogFilterRules.invalid(source));
    }
    return trackComplianceResult(
      'update_calendar_day',
      await _repository.updateCalendarDay(
        CalendarDayEdit(
          day: DateTime(params.day.year, params.day.month, params.day.day),
          isWorkingDay: params.isWorkingDay,
          note: note,
        ),
      ),
      properties: {'working': params.isWorkingDay},
    );
  }
}
