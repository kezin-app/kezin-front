import 'package:client_events/src/features/event_page/domain/entities/join_outcome.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/cancel_join_request_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/confirm_attendance_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_waitlist_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_waitlist_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/event_page_fixtures.dart';

class _MockRepository extends Mock implements ParticipationRepository {}

class _MockGate extends Mock implements BeforeFirstJoinGate {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockGate gate;
  late _MockAnalyticsProvider analytics;
  late List<AnalyticsEvent> tracked;

  final going = myParticipation(relation: ParticipationRelation.going);

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(AcknowledgmentKind.participant);
    registerFallbackValue(UserGender.female);
  });

  setUp(() {
    repository = _MockRepository();
    gate = _MockGate();
    analytics = _MockAnalyticsProvider();
    tracked = [];
    when(() => analytics.track(any())).thenAnswer((invocation) async {
      tracked.add(invocation.positionalArguments.first as AnalyticsEvent);
    });
    Analytics.initialize([analytics]);
    when(
      () => gate.ensure(any()),
    ).thenAnswer((_) async => const Right(true));
  });

  JoinEventParams params({UserGender? gender}) => JoinEventParams(
    eventId: 'e-1',
    gate: gate,
    gender: gender,
    categoryId: 'c-1',
    eventType: 'public',
    idempotencyKey: 'key-1',
  );

  void joinReturns(Either<Failure, MyParticipation> result) => when(
    () => repository.join(any(), idempotencyKey: any(named: 'idempotencyKey')),
  ).thenAnswer((_) async => result);

  group('JoinEventUseCase', () {
    test('runs the gate, then joins with one key and counts a join', () async {
      joinReturns(Right(going));

      final result = await JoinEventUseCase(repository)(params());

      expect(result, Right<Failure, JoinOutcome>(JoinSucceeded(going)));
      verifyInOrder([
        () => gate.ensure(AcknowledgmentKind.participant),
        () => repository.join('e-1', idempotencyKey: 'key-1'),
      ]);
      final counters = tracked.whereType<ProductAnalyticsEvent>().toList();
      expect(counters, hasLength(1));
      expect(counters.single.kind, ProductAnalyticsName.join);
      expect(counters.single.categoryId, 'c-1');
      expect(counters.single.eventType, 'public');
    });

    test('a person who backs out of the gate sends nothing', () async {
      when(
        () => gate.ensure(any()),
      ).thenAnswer((_) async => const Right(false));

      final result = await JoinEventUseCase(repository)(params());

      expect(result, const Right<Failure, JoinOutcome>(JoinDeclined()));
      verifyNever(
        () => repository.join(
          any(),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      );
      expect(tracked, isEmpty);
    });

    test('a gate that cannot read its state is a failure', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(
        () => gate.ensure(any()),
      ).thenAnswer((_) async => const Left(failure));

      final result = await JoinEventUseCase(repository)(params());

      expect(result, const Left<Failure, JoinOutcome>(failure));
      verifyNever(
        () => repository.join(
          any(),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      );
    });

    test('the private gender is stored before the join (Q-GENDER)', () async {
      when(
        () => repository.declareGender(any()),
      ).thenAnswer((_) async => const Right(unit));
      joinReturns(Right(going));

      await JoinEventUseCase(repository)(params(gender: UserGender.male));

      verifyInOrder([
        () => repository.declareGender(UserGender.male),
        () => repository.join('e-1', idempotencyKey: 'key-1'),
      ]);
    });

    test('a gender that cannot be stored stops the join', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(
        () => repository.declareGender(any()),
      ).thenAnswer((_) async => const Left(failure));

      final result = await JoinEventUseCase(repository)(
        params(gender: UserGender.male),
      );

      expect(result, const Left<Failure, JoinOutcome>(failure));
      verifyNever(
        () => repository.join(
          any(),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      );
    });

    test('an expected refusal is an answer: not tracked, no counter', () async {
      joinReturns(
        const Left(
          ParticipationFailure(
            reason: ParticipationFailureReason.eventFull,
            source: 'test',
          ),
        ),
      );

      final result = await JoinEventUseCase(repository)(params());

      expect(result.isLeft(), isTrue);
      expect(tracked, isEmpty);
    });

    test('an unexpected failure is tracked once, without a counter', () async {
      joinReturns(const Left(NoConnectionFailure(source: 'test')));

      await JoinEventUseCase(repository)(params());

      expect(tracked, hasLength(1));
      expect(tracked.single, isNot(isA<ProductAnalyticsEvent>()));
    });

    test('a throwing repository is an unknown failure', () async {
      when(
        () => repository.join(
          any(),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenThrow(StateError('x'));

      final result = await JoinEventUseCase(repository)(params());

      expect(result.fold((f) => f, (_) => null), isA<UnknownFailure>());
    });

    test('each action gets its own key by default', () {
      final first = JoinEventParams(eventId: 'e-1', gate: gate);
      final second = JoinEventParams(eventId: 'e-1', gate: gate);

      expect(first.idempotencyKey, isNot(second.idempotencyKey));
    });
  });

  group('JoinWaitlistUseCase', () {
    test(
      'runs the gate and takes a waitlist place, not counted as join',
      () async {
        when(
          () => repository.joinWaitlist(any()),
        ).thenAnswer(
          (_) async => Right(
            myParticipation(
              relation: ParticipationRelation.waitlisted,
              waitlistPosition: 2,
            ),
          ),
        );

        final result = await JoinWaitlistUseCase(repository)(params());

        expect(result.isRight(), isTrue);
        verify(() => gate.ensure(AcknowledgmentKind.participant)).called(1);
        expect(tracked, isEmpty);
      },
    );

    test('backing out of the gate sends nothing', () async {
      when(
        () => gate.ensure(any()),
      ).thenAnswer((_) async => const Right(false));

      final result = await JoinWaitlistUseCase(repository)(params());

      expect(result, const Right<Failure, JoinOutcome>(JoinDeclined()));
      verifyNever(() => repository.joinWaitlist(any()));
    });
  });

  group('the other actions', () {
    test(
      'read, cancel, leave and confirm call one repository method',
      () async {
        when(() => repository.getMine(any()))
            .thenAnswer((_) async => Right(going));
        when(
          () => repository.cancelJoinRequest(any()),
        ).thenAnswer((_) async => Right(going));
        when(
          () => repository.leaveWaitlist(any()),
        ).thenAnswer((_) async => Right(going));
        when(() => repository.leave(any()))
            .thenAnswer((_) async => Right(going));
        when(
          () => repository.confirmAttendance(any()),
        ).thenAnswer((_) async => Right(going));
        const id = EventIdParams('e-1');

        await GetMyParticipationUseCase(repository)(id);
        await CancelJoinRequestUseCase(repository)(id);
        await LeaveWaitlistUseCase(repository)(id);
        await LeaveEventUseCase(repository)(id);
        final confirmed = await ConfirmAttendanceUseCase(repository)(id);

        expect(confirmed.isRight(), isTrue);
        verify(() => repository.getMine('e-1')).called(1);
        verify(() => repository.cancelJoinRequest('e-1')).called(1);
        verify(() => repository.leaveWaitlist('e-1')).called(1);
        verify(() => repository.leave('e-1')).called(1);
        verify(() => repository.confirmAttendance('e-1')).called(1);
      },
    );

    test(
      'a confirmation is counted as the anonymous confirm counter',
      () async {
        when(
          () => repository.confirmAttendance(any()),
        ).thenAnswer((_) async => Right(going));

        await ConfirmAttendanceUseCase(repository)(const EventIdParams('e-1'));

        expect(
          tracked.whereType<ProductAnalyticsEvent>().single.kind,
          ProductAnalyticsName.confirm,
        );
      },
    );

    test('a failed confirmation counts nothing', () async {
      when(() => repository.confirmAttendance(any())).thenAnswer(
        (_) async => const Left(
          ParticipationFailure(
            reason: ParticipationFailureReason.confirmationWindow,
            source: 'test',
          ),
        ),
      );

      await ConfirmAttendanceUseCase(repository)(const EventIdParams('e-1'));

      expect(tracked, isEmpty);
    });
  });
}
