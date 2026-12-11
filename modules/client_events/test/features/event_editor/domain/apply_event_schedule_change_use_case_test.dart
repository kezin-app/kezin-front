import 'package:client_events/src/features/event_editor/domain/entities/event_schedule.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/apply_event_schedule_change_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final useCase = ApplyEventScheduleChangeUseCase();
  final now = DateTime.utc(2026, 12, 30, 6);

  Future<EventSchedule> apply(
    EventScheduleChange change, {
    EventSchedule schedule = const EventSchedule(),
  }) async => (await useCase(
    ApplyEventScheduleChangeParams(
      schedule: schedule,
      change: change,
      now: now,
    ),
  )).getOrElse(() => throw StateError('failed'));

  test('a typed date gets its year (BRQ-04 R18, AC24)', () async {
    final schedule = await apply(
      const ScheduleDateTyped(end: false, day: 5, month: 1),
    );

    expect(schedule.startDate, DateTime(2027, 1, 5));
  });

  test('a start time prefills the end two hours later (R19, AC25)', () async {
    final dated = await apply(
      ScheduleDatePicked(end: false, date: DateTime(2026, 12, 31)),
    );

    final schedule = await apply(
      const ScheduleTimeSet(end: false, time: DraftClock(23, 0)),
      schedule: dated,
    );

    expect(schedule.endDate, DateTime(2027));
    expect(schedule.endTime, const DraftClock(1, 0));
  });

  test('a time that has passed today is flagged (R2)', () async {
    final dated = await apply(
      ScheduleDatePicked(end: false, date: DateTime(2026, 12, 30)),
    );

    final schedule = await apply(
      const ScheduleTimeSet(end: false, time: DraftClock(9, 0)),
      schedule: dated,
    );

    expect(schedule.startPassed, isTrue);
  });

  test('a start in less than an hour is flagged (A3)', () async {
    final dated = await apply(
      ScheduleDatePicked(end: false, date: DateTime(2026, 12, 30)),
    );

    final schedule = await apply(
      const ScheduleTimeSet(end: false, time: DraftClock(11, 30)),
      schedule: dated,
    );

    expect(schedule.startsWithinHour, isTrue);
  });

  test('an end that is not after the start is flagged (AC2)', () async {
    final started = await apply(
      const ScheduleLoaded(),
    );
    final dated = await apply(
      ScheduleDatePicked(end: false, date: DateTime(2026, 12, 31)),
      schedule: started,
    );
    final timed = await apply(
      const ScheduleTimeSet(end: false, time: DraftClock(18, 0)),
      schedule: dated,
    );

    final schedule = await apply(
      const ScheduleTimeSet(end: true, time: DraftClock(17, 0)),
      schedule: timed,
    );

    expect(schedule.endNotAfterStart, isTrue);
  });

  test(
    'without a clock in the call it measures against the real one',
    () async {
      final result = await useCase(
        const ApplyEventScheduleChangeParams(
          schedule: EventSchedule(),
          change: ScheduleDateTyped(end: false, day: 1, month: 1),
        ),
      );

      expect(result.isRight(), isTrue);
    },
  );
}
