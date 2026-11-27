import 'dart:async';

import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:admin_auth/src/features/session/domain/usecases/get_current_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

void main() {
  late _MockSessionRepository repository;
  late GetCurrentSessionUseCase useCase;

  setUp(() {
    repository = _MockSessionRepository();
    when(() => repository.hasSession()).thenAnswer((_) async => true);
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(_user()));
    when(() => repository.clearSession()).thenAnswer((_) async {});
    useCase = GetCurrentSessionUseCase(repository);
  });

  test('a missing session is signed out without a request', () async {
    when(() => repository.hasSession()).thenAnswer((_) async => false);

    final result = await useCase(_params);

    final session = result.getOrElse(
      () => (user: _user(), accessDenied: true),
    );
    expect(session.user, isNull);
    expect(session.accessDenied, isFalse);
    verifyNever(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    );
    verifyNever(() => repository.clearSession());
  });

  test('an active admin keeps the session', () async {
    final result = await useCase(_params);

    final session = result.getOrElse(() => (user: null, accessDenied: false));
    expect(session.user, _user());
    expect(session.accessDenied, isFalse);
    verifyNever(() => repository.clearSession());
  });

  test('a super admin keeps the session', () async {
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer(
      (_) async => Right<Failure, User>(_user(role: UserRole.superAdmin)),
    );

    final result = await useCase(_params);

    final session = result.getOrElse(() => (user: null, accessDenied: true));
    expect(session.user?.role, UserRole.superAdmin);
    expect(session.accessDenied, isFalse);
  });

  test('a timeout cancels the request and fails', () async {
    final pending = Completer<Either<Failure, User>>();
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) => pending.future);
    final cancelToken = ApiCancelToken();

    final result = await useCase((
      cancelToken: cancelToken,
      timeout: const Duration(milliseconds: 10),
    ));

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<TimeoutFailure>(),
    );
    expect(cancelToken.isCancelled, isTrue);
  });

  test('a non-staff role is denied and the session is cleared', () async {
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(_user(role: UserRole.user)));

    final result = await useCase(_params);

    final session = result.getOrElse(
      () => (user: _user(), accessDenied: false),
    );
    expect(session.user, isNull);
    expect(session.accessDenied, isTrue);
    verify(() => repository.clearSession()).called(1);
  });

  for (final status in [
    UserStatus.blocked,
    UserStatus.deletionRequested,
    UserStatus.deleted,
  ]) {
    test('an inactive ($status) admin is denied and cleared', () async {
      when(
        () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => Right<Failure, User>(_user(status: status)));

      final result = await useCase(_params);

      final session = result.getOrElse(
        () => (user: _user(), accessDenied: false),
      );
      expect(session.user, isNull);
      expect(session.accessDenied, isTrue);
      verify(() => repository.clearSession()).called(1);
    });
  }

  test('a request failure stays a failure and keeps the tokens', () async {
    const failure = UnknownFailure(source: 'users/me');
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => const Left<Failure, User>(failure));

    final result = await useCase(_params);

    expect(result, const Left<Failure, GetCurrentSessionResult>(failure));
    verifyNever(() => repository.clearSession());
  });
}

const GetCurrentSessionParams _params = (cancelToken: null, timeout: null);

User _user({
  UserRole role = UserRole.admin,
  UserStatus status = UserStatus.active,
}) => User(
  id: 'admin-id',
  email: 'admin@example.com',
  role: role,
  status: status,
  isVerified: true,
  createdAt: DateTime.utc(2026),
  isUserDataUploaded: true,
);

class _MockSessionRepository extends Mock implements SessionRepository {}
