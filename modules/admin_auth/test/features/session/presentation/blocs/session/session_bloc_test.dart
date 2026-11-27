import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/session/domain/usecases/get_current_session_use_case.dart';
import 'package:admin_auth/src/features/session/domain/usecases/sign_out_use_case.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/staff_fixtures.dart';

class _MockGetCurrentSessionUseCase extends Mock
    implements GetCurrentSessionUseCase {}

class _MockSignOutUseCase extends Mock implements SignOutUseCase {}

void main() {
  late _MockGetCurrentSessionUseCase getCurrentSession;
  late _MockSignOutUseCase signOut;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getCurrentSession = _MockGetCurrentSessionUseCase();
    signOut = _MockSignOutUseCase();
    when(
      () => signOut(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
  });

  SessionBloc build() => SessionBloc(getCurrentSession, signOut);

  blocTest<SessionBloc, SessionState>(
    'does nothing until a check is requested',
    build: build,
    expect: () => const <SessionState>[],
    verify: (_) => verifyNever(() => getCurrentSession(any())),
  );

  blocTest<SessionBloc, SessionState>(
    'a check with an open session exposes the staff',
    setUp: () => when(
      () => getCurrentSession(any()),
    ).thenAnswer((_) async => const Right<Failure, StaffMember?>(admin)),
    build: build,
    act: (bloc) => bloc.add(const SessionEvent.checkRequested()),
    expect: () => const [
      SessionState(staff: admin, status: StateStatus.success()),
    ],
  );

  blocTest<SessionBloc, SessionState>(
    'a check without a session confirms it is empty',
    setUp: () => when(
      () => getCurrentSession(any()),
    ).thenAnswer((_) async => const Right<Failure, StaffMember?>(null)),
    build: build,
    act: (bloc) => bloc.add(const SessionEvent.checkRequested()),
    expect: () => const [SessionState(status: StateStatus.success())],
  );

  const failure = UnknownFailure(source: 'test');

  blocTest<SessionBloc, SessionState>(
    'a failed check is an error status',
    setUp: () => when(
      () => getCurrentSession(any()),
    ).thenAnswer((_) async => const Left<Failure, StaffMember?>(failure)),
    build: build,
    act: (bloc) => bloc.add(const SessionEvent.checkRequested()),
    expect: () => const [SessionState(status: StateStatus.error(failure))],
  );

  blocTest<SessionBloc, SessionState>(
    'sign-out clears the staff',
    build: build,
    seed: () => const SessionState(staff: admin, status: StateStatus.success()),
    act: (bloc) => bloc.add(const SessionEvent.signOutRequested()),
    expect: () => const [SessionState(status: StateStatus.success())],
    verify: (_) => verify(() => signOut(any())).called(1),
  );
}
