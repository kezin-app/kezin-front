import 'dart:async';

import 'package:client_events/src/features/event_page/domain/entities/join_outcome.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/domain/usecases/cancel_join_request_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/confirm_attendance_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/get_my_participation_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_waitlist_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/leave_waitlist_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/participation/participation_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support/event_page_fixtures.dart';

class _MockGet extends Mock implements GetMyParticipationUseCase {}

class _MockJoin extends Mock implements JoinEventUseCase {}

class _MockJoinWaitlist extends Mock implements JoinWaitlistUseCase {}

class _MockCancel extends Mock implements CancelJoinRequestUseCase {}

class _MockLeaveWaitlist extends Mock implements LeaveWaitlistUseCase {}

class _MockLeave extends Mock implements LeaveEventUseCase {}

class _MockConfirm extends Mock implements ConfirmAttendanceUseCase {}

class _MockGate extends Mock implements BeforeFirstJoinGate {}

void main() {
  late _MockGet get;
  late _MockJoin join;
  late _MockJoinWaitlist joinWaitlist;
  late _MockCancel cancel;
  late _MockLeaveWaitlist leaveWaitlist;
  late _MockLeave leave;
  late _MockConfirm confirm;
  late _MockGate gate;
  late ParticipationBloc bloc;

  final going = myParticipation(relation: ParticipationRelation.going);

  setUpAll(() {
    registerFallbackValue(const EventIdParams('x'));
    registerFallbackValue(JoinEventParams(eventId: 'x', gate: _MockGate()));
  });

  setUp(() {
    get = _MockGet();
    join = _MockJoin();
    joinWaitlist = _MockJoinWaitlist();
    cancel = _MockCancel();
    leaveWaitlist = _MockLeaveWaitlist();
    leave = _MockLeave();
    confirm = _MockConfirm();
    gate = _MockGate();
    bloc = ParticipationBloc(
      'e-1',
      gate,
      get,
      join,
      joinWaitlist,
      cancel,
      leaveWaitlist,
      leave,
      confirm,
    );
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> pressJoin() async {
    bloc.add(
      const ParticipationEvent.joinPressed(
        categoryId: 'c-1',
        eventType: 'public',
      ),
    );
    await settle();
  }

  test('reads the own participation once the page loaded', () async {
    when(() => get(any())).thenAnswer((_) async => Right(going));

    bloc.add(const ParticipationEvent.loaded());
    await settle();

    expect(bloc.state.mine, going);
    expect(bloc.state.loaded, isTrue);
  });

  test('a failed read keeps the page state and says nothing', () async {
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    bloc.add(const ParticipationEvent.loaded());
    await settle();

    expect(bloc.state.mine, isNull);
    expect(bloc.state.failure, isNull);
  });

  group('join', () {
    test(
      'passes the gate and the analytics parameters, then bumps changes',
      () async {
        when(
          () => join(any()),
        ).thenAnswer((_) async => Right(JoinSucceeded(going)));

        await pressJoin();

        final params =
            verify(() => join(captureAny())).captured.single as JoinEventParams;
        expect(params.eventId, 'e-1');
        expect(params.gate, gate);
        expect(params.categoryId, 'c-1');
        expect(params.eventType, 'public');
        expect(bloc.state.mine, going);
        expect(bloc.state.running, isNull);
        expect(bloc.state.changes, 1);
      },
    );

    test(
      'shows the loading state while it runs and drops a second tap',
      () async {
        final completer = Completer<Either<Failure, JoinOutcome>>();
        when(() => join(any())).thenAnswer((_) => completer.future);

        bloc
          ..add(const ParticipationEvent.joinPressed())
          ..add(const ParticipationEvent.joinPressed());
        await settle();
        expect(bloc.state.running, ParticipationAction.join);

        completer.complete(Right(JoinSucceeded(going)));
        await settle();

        verify(() => join(any())).called(1);
        expect(bloc.state.running, isNull);
      },
    );

    test('a person who backs out changes nothing', () async {
      when(
        () => join(any()),
      ).thenAnswer((_) async => const Right(JoinDeclined()));

      await pressJoin();

      expect(bloc.state.mine, isNull);
      expect(bloc.state.changes, 0);
      expect(bloc.state.running, isNull);
      expect(bloc.state.failure, isNull);
    });

    test('a full event reports it and reloads the page (A9)', () async {
      const full = ParticipationFailure(
        reason: ParticipationFailureReason.eventFull,
        source: 't',
      );
      when(() => join(any())).thenAnswer((_) async => const Left(full));

      await pressJoin();

      expect(bloc.state.failure, full);
      expect(bloc.state.failureSerial, 1);
      expect(bloc.state.failedAction, ParticipationAction.join);
      expect(bloc.state.changes, 1);
    });

    test('a network failure keeps the page and can be retried', () async {
      const offline = NoConnectionFailure(source: 't');
      when(() => join(any())).thenAnswer((_) async => const Left(offline));

      await pressJoin();

      expect(bloc.state.failure, offline);
      expect(bloc.state.changes, 0);
      expect(bloc.state.mine, isNull);
    });

    test(
      'a missing gender is asked once and the join retried with it',
      () async {
        const needsGender = ParticipationFailure(
          reason: ParticipationFailureReason.genderNotDeclared,
          source: 't',
        );
        when(() => join(any()))
            .thenAnswer((_) async => const Left(needsGender));
        await pressJoin();
        expect(bloc.state.genderRequests, 1);
        expect(bloc.state.failure, isNull);
        expect(bloc.state.running, isNull);

        when(
          () => join(any()),
        ).thenAnswer((_) async => Right(JoinSucceeded(going)));
        bloc.add(const ParticipationEvent.genderChosen(UserGender.female));
        await settle();

        final params =
            verify(() => join(captureAny())).captured.last as JoinEventParams;
        expect(params.gender, UserGender.female);
        expect(params.categoryId, 'c-1');
        expect(bloc.state.mine, going);
      },
    );
  });

  group('waitlist', () {
    test('joining takes a place and reloads the page', () async {
      final waitlisted = myParticipation(
        relation: ParticipationRelation.waitlisted,
        waitlistPosition: 3,
      );
      when(
        () => joinWaitlist(any()),
      ).thenAnswer((_) async => Right(JoinSucceeded(waitlisted)));

      bloc.add(const ParticipationEvent.waitlistJoinPressed());
      await settle();

      expect(bloc.state.mine?.waitlistPosition, 3);
      expect(bloc.state.changes, 1);
    });

    test('a missing gender on the waitlist retries the waitlist', () async {
      when(() => joinWaitlist(any())).thenAnswer(
        (_) async => const Left(
          ParticipationFailure(
            reason: ParticipationFailureReason.genderNotDeclared,
            source: 't',
          ),
        ),
      );
      bloc.add(const ParticipationEvent.waitlistJoinPressed());
      await settle();
      expect(bloc.state.genderForWaitlist, isTrue);

      when(
        () => joinWaitlist(any()),
      ).thenAnswer((_) async => Right(JoinSucceeded(going)));
      bloc.add(const ParticipationEvent.genderChosen(UserGender.male));
      await settle();

      verifyNever(() => join(any()));
      verify(() => joinWaitlist(any())).called(2);
    });

    test('leaving the waitlist', () async {
      when(() => leaveWaitlist(any())).thenAnswer(
        (_) async => Right(myParticipation()),
      );

      bloc.add(const ParticipationEvent.waitlistLeft());
      await settle();

      expect(bloc.state.mine?.relation, ParticipationRelation.none);
      expect(bloc.state.changes, 1);
    });
  });

  group('the other actions', () {
    test('cancelling a request', () async {
      when(() => cancel(any()))
          .thenAnswer((_) async => Right(myParticipation()));

      bloc.add(const ParticipationEvent.requestCancelled());
      await settle();

      verify(() => cancel(const EventIdParams('e-1'))).called(1);
      expect(bloc.state.changes, 1);
    });

    test('leaving and confirming', () async {
      when(() => leave(any()))
          .thenAnswer((_) async => Right(myParticipation()));
      when(() => confirm(any())).thenAnswer((_) async => Right(going));

      bloc.add(const ParticipationEvent.confirmed());
      await settle();
      bloc.add(const ParticipationEvent.left());
      await settle();

      verify(() => confirm(const EventIdParams('e-1'))).called(1);
      verify(() => leave(const EventIdParams('e-1'))).called(1);
      expect(bloc.state.changes, 2);
    });

    test('a request that was already decided reloads the page', () async {
      when(() => cancel(any())).thenAnswer(
        (_) async => const Left(
          ParticipationFailure(
            reason: ParticipationFailureReason.stateChanged,
            source: 't',
          ),
        ),
      );

      bloc.add(const ParticipationEvent.requestCancelled());
      await settle();

      expect(bloc.state.changes, 1);
      expect(bloc.state.failedAction, ParticipationAction.cancelRequest);
    });

    test('the shown failure is cleared', () async {
      when(() => join(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      await pressJoin();

      bloc.add(const ParticipationEvent.noticeShown());
      await settle();

      expect(bloc.state.failure, isNull);
    });
  });
}
