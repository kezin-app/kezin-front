import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_schedule.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_schedule_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 30 Dec 2026, 11:00 on the Almaty wall clock.
  final now = DateTime.utc(2026, 12, 30, 6);

  EventSchedule apply(
    EventScheduleChange change, {
    EventSchedule current = const EventSchedule(),
    DateTime? at,
  }) => EventScheduleRules.apply(current, change, now: at ?? now);

  EventSchedule startAt(DateTime date, DraftClock time, {DateTime? at}) {
    final dated = apply(ScheduleDatePicked(end: false, date: date), at: at);
    return apply(
      ScheduleTimeSet(end: false, time: time),
      current: dated,
      at: at,
    );
  }

  group('year of a typed date (BRQ-04 R18, AC24)', () {
    test('31.12 on 30 Dec is this year', () {
      final schedule = apply(
        const ScheduleDateTyped(end: false, day: 31, month: 12),
      );

      expect(schedule.startDate, DateTime(2026, 12, 31));
    });

    test('05.01 on 30 Dec is next year', () {
      final schedule = apply(
        const ScheduleDateTyped(end: false, day: 5, month: 1),
      );

      expect(schedule.startDate, DateTime(2027, 1, 5));
    });

    test('a date equal to today stays today (R18)', () {
      final schedule = apply(
        const ScheduleDateTyped(end: false, day: 30, month: 12),
      );

      expect(schedule.startDate, DateTime(2026, 12, 30));
      expect(schedule.startIsToday, isTrue);
    });

    test('yesterday resolves to the same day next year (R18)', () {
      final schedule = apply(
        const ScheduleDateTyped(end: false, day: 29, month: 12),
      );

      expect(schedule.startDate, DateTime(2027, 12, 29));
      expect(schedule.startIsToday, isFalse);
    });

    test('29.02 resolves to the next leap year (AC24)', () {
      final schedule = apply(
        const ScheduleDateTyped(end: false, day: 29, month: 2),
      );

      expect(schedule.startDate, DateTime(2028, 2, 29));
    });

    test('29.02 on 29 Feb of a leap year stays that day (AC24)', () {
      final schedule = apply(
        const ScheduleDateTyped(end: false, day: 29, month: 2),
        at: DateTime.utc(2028, 2, 29, 6),
      );

      expect(schedule.startDate, DateTime(2028, 2, 29));
    });

    test('the day in Almaty counts, not the UTC day (R2)', () {
      // 31 Dec 21:00 UTC is already 1 Jan 02:00 in Almaty.
      final schedule = apply(
        const ScheduleDateTyped(end: false, day: 1, month: 1),
        at: DateTime.utc(2026, 12, 31, 21),
      );

      expect(schedule.startDate, DateTime(2027));
      expect(schedule.startIsToday, isTrue);
    });

    test('a typed end date is never before the start date (R18)', () {
      final start = apply(
        const ScheduleDateTyped(end: false, day: 31, month: 12),
      );

      final sameYear = apply(
        const ScheduleDateTyped(end: true, day: 31, month: 12),
        current: start,
      );
      final nextYear = apply(
        const ScheduleDateTyped(end: true, day: 2, month: 1),
        current: start,
      );
      final earlierDay = apply(
        const ScheduleDateTyped(end: true, day: 30, month: 12),
        current: start,
      );

      expect(sameYear.endDate, DateTime(2026, 12, 31));
      expect(sameYear.endSameDay, isTrue);
      expect(nextYear.endDate, DateTime(2027, 1, 2));
      expect(earlierDay.endDate, DateTime(2027, 12, 30));
    });

    test('a typed end date without a start counts from today (R18)', () {
      final schedule = apply(
        const ScheduleDateTyped(end: true, day: 5, month: 1),
      );

      expect(schedule.endDate, DateTime(2027, 1, 5));
    });

    test('a cleared date is empty (R18)', () {
      final typed = apply(
        const ScheduleDateTyped(end: false, day: 31, month: 12),
      );

      final cleared = apply(
        const ScheduleDateTyped(end: false),
        current: typed,
      );

      expect(cleared.startDate, isNull);
    });
  });

  group('past start (R2)', () {
    test('today with a time that has passed is startPassed', () {
      final schedule = startAt(DateTime(2026, 12, 30), const DraftClock(10, 0));

      expect(schedule.startIsToday, isTrue);
      expect(schedule.startPassed, isTrue);
    });

    test('the very minute of now is already passed', () {
      final schedule = startAt(DateTime(2026, 12, 30), const DraftClock(11, 0));

      expect(schedule.startPassed, isTrue);
    });

    test('today with a later time is in the future', () {
      final schedule = startAt(
        DateTime(2026, 12, 30),
        const DraftClock(18, 30),
      );

      expect(schedule.startPassed, isFalse);
    });

    test('a future day is not passed whatever the time', () {
      final schedule = startAt(DateTime(2026, 12, 31), const DraftClock(0, 5));

      expect(schedule.startPassed, isFalse);
    });

    test('a start with no time is never passed', () {
      final schedule = apply(
        ScheduleDatePicked(end: false, date: DateTime(2026, 12, 30)),
      );

      expect(schedule.startAt, isNull);
      expect(schedule.startPassed, isFalse);
    });
  });

  group('end prefill (R19, AC25)', () {
    test('the end is two hours after the start', () {
      final schedule = startAt(DateTime(2026, 12, 31), const DraftClock(18, 0));

      expect(schedule.endDate, DateTime(2026, 12, 31));
      expect(schedule.endTime, const DraftClock(20, 0));
      expect(
        schedule.endAt,
        schedule.startAt?.add(EventScheduleRules.prefill),
      );
    });

    test('a start at 23:00 prefills 01:00 of the next day', () {
      final schedule = startAt(DateTime(2026, 12, 31), const DraftClock(23, 0));

      expect(schedule.endDate, DateTime(2027));
      expect(schedule.endTime, const DraftClock(1, 0));
      expect(schedule.endNotAfterStart, isFalse);
    });

    test('the prefill keeps the minutes', () {
      final schedule = startAt(
        DateTime(2026, 12, 31),
        const DraftClock(22, 45),
      );

      expect(schedule.endDate, DateTime(2027));
      expect(schedule.endTime, const DraftClock(0, 45));
    });

    test('nothing is prefilled before the start has a time', () {
      final schedule = apply(
        ScheduleDatePicked(end: false, date: DateTime(2026, 12, 31)),
      );

      expect(schedule.endDate, isNull);
      expect(schedule.endTime, isNull);
    });

    test('an end that is already set is kept', () {
      final first = startAt(DateTime(2026, 12, 31), const DraftClock(18, 0));

      final moved = apply(
        const ScheduleTimeSet(end: false, time: DraftClock(19, 0)),
        current: first,
      );

      expect(moved.startTime, const DraftClock(19, 0));
      expect(moved.endTime, const DraftClock(20, 0));
      expect(moved.endDate, DateTime(2026, 12, 31));
    });

    test('an end typed first is not overwritten by a later start', () {
      final withEnd = apply(
        const ScheduleDateTyped(end: true, day: 1, month: 1),
      );

      final schedule = apply(
        const ScheduleTimeSet(end: false, time: DraftClock(18, 0)),
        current: apply(
          ScheduleDatePicked(end: false, date: DateTime(2026, 12, 31)),
          current: withEnd,
        ),
      );

      expect(schedule.endDate, DateTime(2027));
      expect(schedule.endTime, isNull);
      expect(schedule.endAt, isNull);
    });

    test('changing the end never prefills anything', () {
      final schedule = apply(
        const ScheduleTimeSet(end: true, time: DraftClock(20, 0)),
      );

      expect(schedule.endTime, const DraftClock(20, 0));
      expect(schedule.startDate, isNull);
      expect(schedule.startTime, isNull);
    });
  });

  group('end after start (AC2)', () {
    EventSchedule withEnd(DateTime date, DraftClock time) => apply(
      ScheduleTimeSet(end: true, time: time),
      current: apply(
        ScheduleDatePicked(end: true, date: date),
        current: startAt(DateTime(2026, 12, 31), const DraftClock(18, 0)),
      ),
    );

    test('an end equal to the start is endNotAfterStart', () {
      final schedule = withEnd(DateTime(2026, 12, 31), const DraftClock(18, 0));

      expect(schedule.endNotAfterStart, isTrue);
    });

    test('an end before the start is endNotAfterStart', () {
      final schedule = withEnd(DateTime(2026, 12, 31), const DraftClock(9, 0));

      expect(schedule.endNotAfterStart, isTrue);
    });

    test('an end an earlier day is endNotAfterStart', () {
      final schedule = withEnd(DateTime(2026, 12, 30), const DraftClock(23, 0));

      expect(schedule.endNotAfterStart, isTrue);
    });

    test('an end after the start is fine', () {
      final schedule = withEnd(DateTime(2026, 12, 31), const DraftClock(18, 1));

      expect(schedule.endNotAfterStart, isFalse);
    });

    test('an end without a start is not compared', () {
      final schedule = apply(
        const ScheduleTimeSet(end: true, time: DraftClock(9, 0)),
        current: apply(
          ScheduleDatePicked(end: true, date: DateTime(2026, 12, 31)),
        ),
      );

      expect(schedule.endNotAfterStart, isFalse);
    });
  });

  group('start within an hour (A3)', () {
    test('30 minutes ahead is soon', () {
      final schedule = startAt(
        DateTime(2026, 12, 30),
        const DraftClock(11, 30),
      );

      expect(schedule.startsWithinHour, isTrue);
      expect(schedule.startPassed, isFalse);
    });

    test('exactly an hour ahead is not soon', () {
      final schedule = startAt(DateTime(2026, 12, 30), const DraftClock(12, 0));

      expect(schedule.startsWithinHour, isFalse);
    });

    test('a start that has passed is not soon', () {
      final schedule = startAt(
        DateTime(2026, 12, 30),
        const DraftClock(10, 30),
      );

      expect(schedule.startsWithinHour, isFalse);
      expect(schedule.startPassed, isTrue);
    });
  });

  group('instants and changes', () {
    test('the instants are UTC, the wall clock is Almaty (R2)', () {
      final schedule = startAt(DateTime(2026, 12, 31), const DraftClock(18, 0));

      expect(schedule.startAt, DateTime.utc(2026, 12, 31, 13));
      expect(schedule.endAt, DateTime.utc(2026, 12, 31, 15));
    });

    test('opening on the Draft instants shows their Almaty wall values', () {
      final start = DateTime.utc(2026, 12, 31, 20);
      final end = DateTime.utc(2026, 12, 31, 22);

      final schedule = apply(ScheduleLoaded(startAt: start, endAt: end));

      expect(schedule.startDate, DateTime(2027));
      expect(schedule.startTime, const DraftClock(1, 0));
      expect(schedule.endDate, DateTime(2027));
      expect(schedule.endTime, const DraftClock(3, 0));
      expect(schedule.startAt, start);
      expect(schedule.endAt, end);
      expect(almatyWallTime(start), DateTime(2027, 1, 1, 1));
    });

    test('opening never prefills a missing end', () {
      final schedule = apply(
        ScheduleLoaded(startAt: DateTime.utc(2026, 12, 31, 13)),
      );

      expect(schedule.startTime, const DraftClock(18, 0));
      expect(schedule.endDate, isNull);
      expect(schedule.endAt, isNull);
    });

    test('opening on nothing is an empty sheet', () {
      final filled = startAt(DateTime(2026, 12, 31), const DraftClock(18, 0));

      expect(apply(const ScheduleLoaded(), current: filled), isNot(filled));
      expect(
        apply(const ScheduleLoaded(), current: filled).startDate,
        isNull,
      );
    });

    test('a picked date drops the time of day', () {
      final schedule = apply(
        ScheduleDatePicked(end: false, date: DateTime(2026, 12, 31, 15, 40)),
      );

      expect(schedule.startDate, DateTime(2026, 12, 31));
    });

    test('a cleared time clears the instant', () {
      final filled = startAt(DateTime(2026, 12, 31), const DraftClock(18, 0));

      final cleared = apply(
        const ScheduleTimeSet(end: false),
        current: filled,
      );

      expect(cleared.startTime, isNull);
      expect(cleared.startAt, isNull);
    });
  });
}
