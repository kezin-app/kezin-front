import 'dart:async';

import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/features/staff_session/data/datasources/staff_session_remote_data_source.dart';
import 'package:admin_auth/src/features/staff_session/data/repositories/staff_session_repository_impl.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_refresh_token_invalid_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_superseded_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/admin_api_errors.dart';
import '../../../../helpers/staff_fixtures.dart';

class _MockDataSource extends Mock implements StaffSessionRemoteDataSource {}

void main() {
  late _MockDataSource dataSource;
  late api.StaffAccessTokenStore tokenStore;
  late StaffSessionStore store;
  late StaffSessionRepositoryImpl repository;

  setUp(() {
    dataSource = _MockDataSource();
    tokenStore = api.StaffAccessTokenStore();
    store = StaffSessionStore(tokenStore);
    repository = StaffSessionRepositoryImpl(dataSource, store);
  });

  Failure? failureOf(Either<Failure, Object?> result) =>
      result.fold((failure) => failure, (_) => null);

  group('refresh', () {
    test('opens the session with the new token', () async {
      when(
        dataSource.refresh,
      ).thenAnswer((_) async => sessionResponse(accessToken: 'access-2'));

      final result = await repository.refresh();

      expect(result, const Right<Failure, StaffMember>(admin));
      expect(tokenStore.token, 'access-2');
      expect(store.staff, admin);
    });

    test('concurrent calls share one request', () async {
      final response = Completer<api.AuthStaffSessionResponse>();
      when(dataSource.refresh).thenAnswer((_) => response.future);

      final first = repository.refresh();
      final second = repository.refresh();
      response.complete(sessionResponse(accessToken: 'access-2'));

      expect((await first).isRight(), isTrue);
      expect((await second).isRight(), isTrue);
      verify(dataSource.refresh).called(1);

      when(
        dataSource.refresh,
      ).thenAnswer((_) async => sessionResponse(accessToken: 'access-3'));
      await repository.refresh();
      verify(dataSource.refresh).called(1);
      expect(tokenStore.token, 'access-3');
    });

    test('maps the refusals', () async {
      Future<Failure?> refusal(int status, String code) async {
        when(dataSource.refresh).thenThrow(adminApiError(status, code));
        return failureOf(await repository.refresh());
      }

      expect(
        await refusal(401, 'REFRESH_TOKEN_INVALID'),
        isA<StaffRefreshTokenInvalidFailure>(),
      );
      expect(
        await refusal(401, 'SESSION_IDLE_EXPIRED'),
        isA<StaffSessionEndedFailure>().having(
          (failure) => failure.reason,
          'reason',
          StaffSessionEndReason.idle,
        ),
      );
      for (final (status, code) in [
        (401, 'SESSION_REVOKED'),
        (403, 'ACCOUNT_SUSPENDED'),
      ]) {
        expect(
          await refusal(status, code),
          isA<StaffSessionEndedFailure>().having(
            (failure) => failure.reason,
            'reason',
            StaffSessionEndReason.revoked,
          ),
        );
      }
      expect(
        await refusal(422, 'VALIDATION_FAILED'),
        isA<api.AdminApiFailure>(),
      );
    });

    test('a transport failure stays as it is', () async {
      when(dataSource.refresh).thenThrow(connectionError());

      expect(failureOf(await repository.refresh()), isA<NoConnectionFailure>());
    });

    test('does not reopen a session dropped while it ran', () async {
      store.open(accessToken: 'access-1', staff: admin);
      final response = Completer<api.AuthStaffSessionResponse>();
      when(dataSource.refresh).thenAnswer((_) => response.future);

      final refresh = repository.refresh();
      repository.endSession(StaffSessionEndReason.idle);
      response.complete(sessionResponse(accessToken: 'access-2'));

      expect(failureOf(await refresh), isA<StaffSessionSupersededFailure>());
      expect(tokenStore.token, isNull);
    });

    test('a sign-out during a refresh leaves no end reason', () async {
      store.open(accessToken: 'access-1', staff: admin);
      final response = Completer<api.AuthStaffSessionResponse>();
      when(dataSource.refresh).thenAnswer((_) => response.future);
      when(dataSource.signOut).thenAnswer((_) async {});

      final refresh = repository.refresh();
      await repository.signOut();
      response.complete(sessionResponse(accessToken: 'access-2'));

      expect(failureOf(await refresh), isA<StaffSessionSupersededFailure>());
      expect(
        repository.lastEndReason,
        const Right<Failure, StaffSessionEndReason?>(null),
      );
    });
  });

  group('currentStaff', () {
    test('keeps the staff member from auth/me', () async {
      store.open(accessToken: 'access-1', staff: moderator);
      when(dataSource.currentStaff).thenAnswer((_) async => meResponse());

      final result = await repository.currentStaff();

      expect(result, const Right<Failure, StaffMember>(admin));
      expect(store.staff, admin);
    });

    test('maps SESSION_IDLE_EXPIRED to an idle end', () async {
      when(
        dataSource.currentStaff,
      ).thenThrow(adminApiError(401, 'SESSION_IDLE_EXPIRED'));

      expect(
        failureOf(await repository.currentStaff()),
        isA<StaffSessionEndedFailure>().having(
          (failure) => failure.reason,
          'reason',
          StaffSessionEndReason.idle,
        ),
      );
    });
  });

  group('signOut', () {
    test('calls the server and drops the session', () async {
      store.open(accessToken: 'access-1', staff: admin);
      when(dataSource.signOut).thenAnswer((_) async {});

      await repository.signOut();

      verify(dataSource.signOut).called(1);
      expect(tokenStore.token, isNull);
      expect(store.staff, isNull);
      expect(
        repository.lastEndReason,
        const Right<Failure, StaffSessionEndReason?>(null),
      );
    });

    test('drops the session when the server call fails', () async {
      store.open(accessToken: 'access-1', staff: admin);
      when(dataSource.signOut).thenThrow(connectionError());

      await repository.signOut();

      expect(tokenStore.token, isNull);
    });
  });

  group('endSession', () {
    test('drops an open session and emits the reason', () async {
      store.open(accessToken: 'access-1', staff: admin);
      final ended = expectLater(
        repository.sessionEnded,
        emits(
          const Right<Failure, StaffSessionEndReason>(
            StaffSessionEndReason.revoked,
          ),
        ),
      );

      repository.endSession(StaffSessionEndReason.revoked);

      await ended;
      expect(tokenStore.token, isNull);
      expect(
        repository.lastEndReason,
        const Right<Failure, StaffSessionEndReason?>(
          StaffSessionEndReason.revoked,
        ),
      );
    });

    test('without an open session keeps the reason and emits nothing', () {
      final emitted = <Either<Failure, StaffSessionEndReason>>[];
      final subscription = repository.sessionEnded.listen(emitted.add);
      addTearDown(subscription.cancel);

      repository.endSession(StaffSessionEndReason.idle);

      expect(
        repository.lastEndReason,
        const Right<Failure, StaffSessionEndReason?>(
          StaffSessionEndReason.idle,
        ),
      );
      expect(emitted, isEmpty);
    });
  });
}
