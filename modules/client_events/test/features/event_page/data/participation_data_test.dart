import 'package:client_events/src/common/participation/data/api/kezin_participation_api.dart'
    as api;
import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart'
    as page_api;
import 'package:client_events/src/features/event_page/data/datasources/participation_remote_data_source.dart';
import 'package:client_events/src/features/event_page/data/mappers/event_page_mapper.dart';
import 'package:client_events/src/features/event_page/data/mappers/participation_mapper.dart';
import 'package:client_events/src/features/event_page/data/repositories/participation_repository_impl.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_page_fixtures.dart';

class _MockRemote extends Mock implements ParticipationRemoteDataSource {}

void _registerFallbacks() =>
    registerFallbackValue(api.UserGenderUpdateRequestGender.female);

Map<String, Object?> _goingJson({String confirmation = 'none'}) => {
  'event_id': 'e-1',
  'relation': 'going',
  'participation_id': 'p-1',
  'status': 'going',
  'join_mode': 'instant',
  'join_request': null,
  'waitlist': null,
  'confirmation': {
    'status': confirmation,
    'confirmed_at': null,
    'source': null,
    'reset_at': null,
  },
  'confirmation_window': {
    'opens_at': '2026-12-05T03:00:00Z',
    'closes_at': '2026-12-06T03:00:00Z',
  },
  'leave_is_late_withdrawal': true,
  'reliability_restriction': null,
  'unknown_key': 1,
};

DioException _status(int status, String errorCode) {
  final request = RequestOptions(path: '/v1/events/e-1/participation/join');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: {
        'message': 'No',
        'code': status,
        'details': {'status_code': status, 'error_code': errorCode},
      },
    ),
  );
}

void main() {
  group('mapper', () {
    test('maps a participant with the confirmation window', () {
      final mine = api.ParticipationMeResponse.fromJson(
        _goingJson(confirmation: 'reset'),
      ).toEntity();

      expect(mine.relation, ParticipationRelation.going);
      expect(mine.joinMode, ParticipationJoinMode.instant);
      expect(mine.confirmation, ConfirmationStatus.reset);
      expect(mine.confirmationOpensAt, DateTime.utc(2026, 12, 5, 3));
      expect(mine.confirmationClosesAt, DateTime.utc(2026, 12, 6, 3));
      expect(mine.leaveIsLateWithdrawal, isTrue);
      expect(mine.restriction, isNull);
    });

    test('maps a restricted request with the appeal handle', () {
      final mine = api.ParticipationMeResponse.fromJson({
        'event_id': 'e-1',
        'relation': 'pending',
        'join_mode': 'request',
        'waitlist': null,
        'reliability_restriction': {
          'restriction_id': 'r-1',
          'decision_id': 'd-1',
          'reason': 'Attendance below 50%',
          'appealable': true,
        },
      }).toEntity();

      expect(mine.relation, ParticipationRelation.pending);
      expect(mine.joinMode, ParticipationJoinMode.request);
      expect(mine.restriction?.decisionId, 'd-1');
      expect(mine.restriction?.appealable, isTrue);
      expect(mine.confirmationOpensAt, isNull);
    });

    test('maps the waitlist position', () {
      final mine = api.ParticipationMeResponse.fromJson({
        'event_id': 'e-1',
        'relation': 'waitlisted',
        'join_mode': 'instant',
        'waitlist': {'waitlist_entry_id': 'w-1', 'position': 4},
      }).toEntity();

      expect(mine.relation, ParticipationRelation.waitlisted);
      expect(mine.waitlistPosition, 4);
    });

    test('an unknown relation or mode reads as the safe default', () {
      final mine = api.ParticipationMeResponse.fromJson({
        'event_id': 'e-1',
        'relation': 'something_new',
        'join_mode': 'something_new',
      }).toEntity();

      expect(mine.relation, ParticipationRelation.none);
      expect(mine.joinMode, ParticipationJoinMode.instant);
    });

    test('the event page reads the viewer state (Story 104.2)', () {
      final event = page_api.EventDetailResponse.fromJson({
        ...guestEventJson(),
        'audience': 'public',
        'viewer': {
          'is_saved': true,
          'participation_status': 'going',
          'waitlist_position': null,
          'join_availability': 'member',
        },
      }).toEntity();

      expect(event.viewer?.isSaved, isTrue);
      expect(event.viewer?.participationStatus, 'going');
      expect(event.viewer?.joinAvailability, JoinAvailability.member);
      expect(event.categoryId, 'c-1');
      expect(event.eventType, 'public');
    });

    test(
      'a guest page has no viewer; an unknown availability is unavailable',
      () {
        expect(
          page_api.EventDetailResponse.fromJson(guestEventJson())
              .toEntity()
              .viewer,
          isNull,
        );
        expect(
          JoinAvailability.fromKey('new_value'),
          JoinAvailability.unavailable,
        );
      },
    );
  });

  group('repository', () {
    late _MockRemote remote;
    late ParticipationRepositoryImpl repository;

    setUpAll(_registerFallbacks);

    setUp(() {
      remote = _MockRemote();
      repository = ParticipationRepositoryImpl(remote);
    });

    Future<ParticipationFailureReason?> joinFails(
      int status,
      String code,
    ) async {
      when(
        () => remote.join(any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenThrow(_status(status, code));
      final result = await repository.join('e-1', idempotencyKey: 'k');
      return result.fold(
        (failure) => failure is ParticipationFailure ? failure.reason : null,
        (_) => null,
      );
    }

    test('join sends the idempotency key and returns the state', () async {
      when(
        () => remote.join(any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenAnswer(
        (_) async => api.ParticipationMeResponse.fromJson(_goingJson()),
      );

      final result = await repository.join('e-1', idempotencyKey: 'key-1');

      expect(
        result.getOrElse(() => throw StateError('no')).relation,
        ParticipationRelation.going,
      );
      verify(() => remote.join('e-1', idempotencyKey: 'key-1')).called(1);
    });

    test('the refusals are typed by their error code', () async {
      expect(
        await joinFails(409, 'EVENT_FULL'),
        ParticipationFailureReason.eventFull,
      );
      expect(
        await joinFails(409, 'GENDER_NOT_DECLARED'),
        ParticipationFailureReason.genderNotDeclared,
      );
      expect(
        await joinFails(403, 'EVENT_RESTRICTION_NOT_MET'),
        ParticipationFailureReason.restrictionNotMet,
      );
      expect(
        await joinFails(404, 'EVENT_NOT_FOUND'),
        ParticipationFailureReason.eventUnavailable,
      );
      expect(
        await joinFails(409, 'EVENT_ALREADY_STARTED'),
        ParticipationFailureReason.notJoinable,
      );
      expect(
        await joinFails(403, 'PRIVATE_EVENT_JOIN_RIGHT_REQUIRED'),
        ParticipationFailureReason.joinRightRequired,
      );
      expect(
        await joinFails(403, 'RISK_ACKNOWLEDGMENT_REQUIRED'),
        ParticipationFailureReason.gateRequired,
      );
      expect(
        await joinFails(409, 'ALREADY_WAITLISTED'),
        ParticipationFailureReason.stateChanged,
      );
      expect(
        await joinFails(409, 'CONFIRMATION_WINDOW_NOT_OPEN'),
        ParticipationFailureReason.confirmationWindow,
      );
    });

    test('an unknown code stays a backend failure', () async {
      expect(await joinFails(500, 'SOMETHING_ELSE'), isNull);
    });

    test('a malformed answer is an invalid-response failure', () async {
      when(() => remote.getMine('e-1')).thenThrow(const FormatException());

      final result = await repository.getMine('e-1');

      expect(result.fold((f) => f, (_) => null), isA<InvalidResponseFailure>());
    });

    test('the gender goes as the private profile field', () async {
      when(() => remote.declareGender(any())).thenAnswer((_) async {});

      final result = await repository.declareGender(UserGender.female);

      expect(result.isRight(), isTrue);
      verify(
        () => remote.declareGender(api.UserGenderUpdateRequestGender.female),
      ).called(1);
    });

    test('every action calls its operation', () async {
      final answer = api.ParticipationMeResponse.fromJson(_goingJson());
      when(() => remote.cancelJoinRequest(any()))
          .thenAnswer((_) async => answer);
      when(() => remote.joinWaitlist(any())).thenAnswer((_) async => answer);
      when(() => remote.leaveWaitlist(any())).thenAnswer((_) async => answer);
      when(() => remote.leave(any())).thenAnswer((_) async => answer);
      when(() => remote.confirmAttendance(any()))
          .thenAnswer((_) async => answer);

      await repository.cancelJoinRequest('e-1');
      await repository.joinWaitlist('e-1');
      await repository.leaveWaitlist('e-1');
      await repository.leave('e-1');
      await repository.confirmAttendance('e-1');

      verify(() => remote.cancelJoinRequest('e-1')).called(1);
      verify(() => remote.joinWaitlist('e-1')).called(1);
      verify(() => remote.leaveWaitlist('e-1')).called(1);
      verify(() => remote.leave('e-1')).called(1);
      verify(() => remote.confirmAttendance('e-1')).called(1);
    });
  });
}
