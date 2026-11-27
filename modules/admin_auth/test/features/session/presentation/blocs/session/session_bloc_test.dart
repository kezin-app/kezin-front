import 'dart:async';

import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:admin_auth/src/features/session/domain/usecases/get_current_session_use_case.dart';
import 'package:admin_auth/src/features/session/domain/usecases/sign_out_use_case.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

void main() {
  late _MockSessionRepository repository;

  SessionBloc build() => SessionBloc(
    GetCurrentSessionUseCase(repository),
    SignOutUseCase(repository),
  );

  setUp(() {
    repository = _MockSessionRepository();
    when(() => repository.hasSession()).thenAnswer((_) async => true);
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(_admin));
    when(() => repository.clearSession()).thenAnswer((_) async {});
    when(
      () => repository.signOut(),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
  });

  blocTest<SessionBloc, SessionState>(
    'does nothing until a check is requested',
    build: build,
    expect: () => const <SessionState>[],
    verify: (_) {
      verifyNever(() => repository.hasSession());
      verifyNever(
        () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      );
    },
  );

  blocTest<SessionBloc, SessionState>(
    'a check loads the signed-in admin once',
    build: build,
    act: (bloc) => bloc.add(const SessionEvent.checkRequested()),
    expect: () => [
      const SessionState(status: StateStatus.loading()),
      SessionState(user: _admin, status: const StateStatus.success()),
    ],
    verify: (_) => verify(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).called(1),
  );

  blocTest<SessionBloc, SessionState>(
    'a denied user ends signed out with accessDenied, then acknowledged',
    setUp: () => when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(_regularUser)),
    build: build,
    act: (bloc) async {
      bloc.add(const SessionEvent.checkRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SessionEvent.accessDeniedAcknowledged());
    },
    expect: () => const [
      SessionState(status: StateStatus.loading()),
      SessionState(accessDenied: true, status: StateStatus.success()),
      SessionState(status: StateStatus.success()),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'a failed check keeps the failure in the status',
    setUp: () => when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => const Left<Failure, User>(_failure)),
    build: build,
    act: (bloc) => bloc.add(const SessionEvent.checkRequested()),
    expect: () => const [
      SessionState(status: StateStatus.loading()),
      SessionState(status: StateStatus.error(_failure)),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'sign-out clears the user',
    build: build,
    seed: () => SessionState(user: _admin, status: const StateStatus.success()),
    act: (bloc) => bloc.add(const SessionEvent.signOutRequested()),
    expect: () => const [SessionState(status: StateStatus.success())],
    verify: (_) => verify(() => repository.signOut()).called(1),
  );

  blocTest<SessionBloc, SessionState>(
    'a failed sign-out still signs the admin out',
    setUp: () => when(
      () => repository.signOut(),
    ).thenAnswer((_) async => const Left<Failure, void>(_failure)),
    build: build,
    seed: () => SessionState(user: _admin, status: const StateStatus.success()),
    act: (bloc) => bloc.add(const SessionEvent.signOutRequested()),
    expect: () => const [SessionState(status: StateStatus.success())],
    // Not an error status: the root routes to the auth wrapper.
    verify: (bloc) {
      expect(bloc.state.user, isNull);
      expect(bloc.state.status.isError, isFalse);
    },
  );

  test('a sign-out during an in-flight check ends signed out', () async {
    final pending = Completer<Either<Failure, User>>();
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) => pending.future);
    final bloc = build()..add(const SessionEvent.checkRequested());
    await Future<void>.delayed(Duration.zero);

    bloc.add(const SessionEvent.signOutRequested());
    await Future<void>.delayed(Duration.zero);
    pending.complete(Right<Failure, User>(_admin));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.user, isNull);
    expect(bloc.state.status.isSuccess, isTrue);
    await bloc.close();
  });
}

const _failure = UnknownFailure(source: 'users/me');

final _admin = User(
  id: 'admin-id',
  email: 'admin@example.com',
  role: UserRole.admin,
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
  isUserDataUploaded: true,
);

final _regularUser = User(
  id: 'user-id',
  email: 'user@example.com',
  role: UserRole.user,
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
  isUserDataUploaded: true,
);

class _MockSessionRepository extends Mock implements SessionRepository {}
