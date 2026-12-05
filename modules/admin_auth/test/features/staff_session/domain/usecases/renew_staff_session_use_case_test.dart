import 'dart:async';

import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/features/staff_session/data/datasources/staff_session_remote_data_source.dart';
import 'package:admin_auth/src/features/staff_session/data/repositories/staff_session_repository_impl.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_refresh_token_invalid_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/renew_staff_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/staff_fixtures.dart';

class _MockRepository extends Mock implements StaffSessionRepository {}

class _MockDataSource extends Mock implements StaffSessionRemoteDataSource {}

void main() {
  setUpAll(() => registerFallbackValue(StaffSessionEndReason.idle));

  group('rules', () {
    late _MockRepository repository;
    late RenewStaffSessionUseCase useCase;

    setUp(() {
      repository = _MockRepository();
      useCase = RenewStaffSessionUseCase(repository);
      when(() => repository.accessToken).thenReturn(const Right('access-1'));
      when(
        () => repository.endSession(any()),
      ).thenReturn(const Right(unit));
    });

    Future<bool> renew(String? errorCode, {String? sentToken = 'access-1'}) =>
        useCase(
          RenewStaffSessionParams(sentToken: sentToken, errorCode: errorCode),
        ).then((result) => result.getOrElse(() => false));

    test('an unreadable token reads as no session', () async {
      when(
        () => repository.accessToken,
      ).thenReturn(const Left(UnknownFailure(source: 'test')));

      expect(await renew('TOKEN_EXPIRED'), isFalse);
      verifyNever(repository.refresh);
    });

    test('no open session: no renewal', () async {
      when(() => repository.accessToken).thenReturn(const Right(null));

      expect(await renew('TOKEN_EXPIRED'), isFalse);
      verifyNever(repository.refresh);
    });

    test('a token renewed meanwhile: retry without a refresh', () async {
      when(() => repository.isTokenOfOpenSession('access-0'))
          .thenReturn(const Right(true));
      expect(await renew('TOKEN_EXPIRED', sentToken: 'access-0'), isTrue);
      verifyNever(repository.refresh);
    });

    test('a token of another session is not retried', () async {
      when(() => repository.isTokenOfOpenSession('access-0'))
          .thenReturn(const Right(false));

      expect(await renew('TOKEN_EXPIRED', sentToken: 'access-0'), isFalse);
      verifyNever(repository.refresh);
      verifyNever(() => repository.endSession(any()));
    });

    test('SESSION_IDLE_EXPIRED ends the session as idle', () async {
      expect(await renew('SESSION_IDLE_EXPIRED'), isFalse);
      verify(() => repository.endSession(StaffSessionEndReason.idle)).called(1);
      verifyNever(repository.refresh);
    });

    test('SESSION_REVOKED ends the session as revoked', () async {
      expect(await renew('SESSION_REVOKED'), isFalse);
      verify(
        () => repository.endSession(StaffSessionEndReason.revoked),
      ).called(1);
    });

    test('an expired token refreshes once and retries', () async {
      when(repository.refresh).thenAnswer((_) async => const Right(admin));

      expect(await renew('TOKEN_EXPIRED'), isTrue);
      verify(repository.refresh).called(1);
      verifyNever(() => repository.endSession(any()));
    });

    test('a refresh refused for idleness ends the session as idle', () async {
      when(repository.refresh).thenAnswer(
        (_) async => const Left(
          StaffSessionEndedFailure(
            source: 'test',
            reason: StaffSessionEndReason.idle,
          ),
        ),
      );

      expect(await renew('TOKEN_EXPIRED'), isFalse);
      verify(() => repository.endSession(StaffSessionEndReason.idle)).called(1);
    });

    test('an invalid refresh cookie ends the session as revoked', () async {
      when(repository.refresh).thenAnswer(
        (_) async =>
            const Left(StaffRefreshTokenInvalidFailure(source: 'test')),
      );

      expect(await renew('INVALID_TOKEN'), isFalse);
      verify(
        () => repository.endSession(StaffSessionEndReason.revoked),
      ).called(1);
    });

    test('a transport failure keeps the session', () async {
      when(repository.refresh).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      expect(await renew('TOKEN_EXPIRED'), isFalse);
      verifyNever(() => repository.endSession(any()));
    });
  });

  test('concurrent 401s share a single refresh', () async {
    final dataSource = _MockDataSource();
    final tokenStore = api.StaffAccessTokenStore();
    final store = StaffSessionStore(tokenStore)
      ..open(accessToken: 'access-1', staff: admin);
    final useCase = RenewStaffSessionUseCase(
      StaffSessionRepositoryImpl(dataSource, store),
    );
    final response = Completer<api.AuthStaffSessionResponse>();
    when(dataSource.refresh).thenAnswer((_) => response.future);

    const params = RenewStaffSessionParams(
      sentToken: 'access-1',
      errorCode: 'TOKEN_EXPIRED',
    );
    final renewals = [for (var i = 0; i < 3; i++) useCase(params)];
    response.complete(sessionResponse(accessToken: 'access-2'));
    final results = await Future.wait(renewals);

    expect(results.map((result) => result.getOrElse(() => false)), [
      true,
      true,
      true,
    ]);
    verify(dataSource.refresh).called(1);
    expect(tokenStore.token, 'access-2');

    // A late 401 for the old token retries without another refresh.
    expect((await useCase(params)).getOrElse(() => false), isTrue);
    verifyNever(dataSource.refresh);
  });
}
