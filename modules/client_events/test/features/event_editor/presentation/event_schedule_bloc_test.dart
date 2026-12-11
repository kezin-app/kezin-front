import 'package:client_events/src/features/event_editor/domain/entities/event_schedule.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/apply_event_schedule_change_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_schedule/event_schedule_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApply extends Mock implements ApplyEventScheduleChangeUseCase {}

void main() {
  late _MockApply apply;

  setUpAll(
    () => registerFallbackValue(
      const ApplyEventScheduleChangeParams(
        schedule: EventSchedule(),
        change: ScheduleLoaded(),
      ),
    ),
  );

  setUp(() => apply = _MockApply());

  EventScheduleBloc build() {
    final bloc = EventScheduleBloc(apply);
    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  test('«Когда» is not ready before it read the Draft', () {
    expect(build().state, const EventScheduleState());
    expect(build().state.ready, isFalse);
  });

  test('every change goes through the use case with the current schedule '
      '(R18, R19)', () async {
    final first = EventSchedule(startDate: DateTime(2026, 12, 14));
    final second = EventSchedule(
      startDate: DateTime(2026, 12, 14),
      startTime: const DraftClock(10, 0),
      endDate: DateTime(2026, 12, 14),
      endTime: const DraftClock(12, 0),
      startAt: DateTime.utc(2026, 12, 14, 5),
      endAt: DateTime.utc(2026, 12, 14, 7),
    );
    final answers = [first, second];
    when(() => apply(any()))
        .thenAnswer((_) async => Right(answers.removeAt(0)));
    const typed = ScheduleDateTyped(end: false, day: 14, month: 12);
    const time = ScheduleTimeSet(end: false, time: DraftClock(10, 0));
    final bloc = build()
      ..add(const EventScheduleEvent.changed(typed))
      ..add(const EventScheduleEvent.changed(time));
    await settle();

    expect(bloc.state, EventScheduleState(schedule: second, ready: true));
    expect(verify(() => apply(captureAny())).captured, [
      const ApplyEventScheduleChangeParams(
        schedule: EventSchedule(),
        change: typed,
      ),
      ApplyEventScheduleChangeParams(schedule: first, change: time),
    ]);
  });

  test('a change the use case cannot apply keeps the schedule', () async {
    when(
      () => apply(any()),
    ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));
    final bloc = build()
      ..add(const EventScheduleEvent.changed(ScheduleLoaded()));
    await settle();

    expect(bloc.state, const EventScheduleState());
  });
}
