import 'package:client_events/src/features/event_editor/domain/entities/event_schedule.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_schedule_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ApplyEventScheduleChangeParams extends Equatable {
  const ApplyEventScheduleChangeParams({
    required this.schedule,
    required this.change,
    this.now,
  });

  final EventSchedule schedule;
  final EventScheduleChange change;

  /// The instant "today" and "in the future" are measured against; the
  /// clock by default.
  final DateTime? now;

  @override
  List<Object?> get props => [schedule, change, now];
}

/// One change of the «Когда» sheet (BRQ-04 R2, R18, R19, A3): a typed date
/// gets its year (the nearest future date, AC24), an empty end is prefilled
/// two hours after the start (AC25), and the result is checked against the
/// clock (a time that has passed, an end not after the start, a start in
/// less than an hour).
@lazySingleton
class ApplyEventScheduleChangeUseCase
    extends UseCase<EventSchedule, ApplyEventScheduleChangeParams> {
  ApplyEventScheduleChangeUseCase();

  @override
  FutureEither<EventSchedule> call(
    ApplyEventScheduleChangeParams params,
  ) async => Right(
    EventScheduleRules.apply(
      params.schedule,
      params.change,
      now: params.now ?? DateTime.now().toUtc(),
    ),
  );
}
