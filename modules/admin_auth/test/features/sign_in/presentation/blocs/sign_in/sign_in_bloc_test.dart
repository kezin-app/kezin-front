import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart';
import 'package:admin_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/session_end_reason.dart';
import '../../../../../helpers/staff_fixtures.dart';

class _MockSignInUseCase extends Mock implements SignInUseCase {}

final _now = DateTime.utc(2026, 11, 27, 10);

void main() {
  late _MockSignInUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const SignInParams(email: '', password: ''));
  });

  setUp(() {
    useCase = _MockSignInUseCase();
  });

  SignInBloc build() =>
      SignInBloc(useCase, sessionEndReasonUseCase(), now: () => _now);

  void answer(Either<Failure, StaffMember> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  const filled = SignInState(email: 'admin@example.test', password: 'secret');

  blocTest<SignInBloc, SignInState>(
    'started reads why the last session ended',
    build: () => SignInBloc(
      useCase,
      sessionEndReasonUseCase(StaffSessionEndReason.idle),
      now: () => _now,
    ),
    act: (bloc) => bloc.add(const SignInEvent.started()),
    expect: () => [
      const SignInState(sessionEndReason: StaffSessionEndReason.idle),
    ],
  );

  blocTest<SignInBloc, SignInState>(
    'started without an ended session changes nothing',
    build: build,
    act: (bloc) => bloc.add(const SignInEvent.started()),
    expect: () => const <SignInState>[],
  );

  blocTest<SignInBloc, SignInState>(
    'field changes update the state',
    build: build,
    act: (bloc) => bloc
      ..add(const SignInEvent.emailChanged('admin@example.test'))
      ..add(const SignInEvent.passwordChanged('secret')),
    expect: () => [
      const SignInState(email: 'admin@example.test'),
      filled,
    ],
  );

  blocTest<SignInBloc, SignInState>(
    'submit sends e-mail and password and succeeds',
    setUp: () => answer(const Right(admin)),
    build: build,
    seed: () => filled,
    act: (bloc) => bloc.add(const SignInEvent.submitted()),
    expect: () => [
      filled.copyWith(status: const StateStatus.loading()),
      filled.copyWith(status: const StateStatus.success()),
    ],
    verify: (_) {
      final params =
          verify(() => useCase(captureAny())).captured.single as SignInParams;
      expect(params.email, 'admin@example.test');
      expect(params.password, 'secret');
    },
  );

  const invalid = StaffCredentialsInvalidFailure(source: 'test');

  blocTest<SignInBloc, SignInState>(
    'a failure is kept and the form stays enabled',
    setUp: () => answer(const Left(invalid)),
    build: build,
    seed: () => filled,
    act: (bloc) => bloc.add(const SignInEvent.submitted()),
    expect: () => [
      filled.copyWith(status: const StateStatus.loading()),
      filled.copyWith(
        status: const StateStatus.error(invalid),
        failure: invalid,
      ),
    ],
    verify: (bloc) => expect(bloc.state.isEditable, isTrue),
  );

  final blockedUntil = _now.add(const Duration(minutes: 15));
  final locked = StaffAccountLockedFailure(
    source: 'test',
    blockedUntil: blockedUntil,
  );

  blocTest<SignInBloc, SignInState>(
    'a lockout with a future end sets lockedUntil',
    setUp: () => answer(Left(locked)),
    build: build,
    seed: () => filled,
    act: (bloc) => bloc.add(const SignInEvent.submitted()),
    skip: 1,
    expect: () => [
      filled.copyWith(
        status: StateStatus.error(locked),
        failure: locked,
        lockedUntil: blockedUntil,
        lockedEmail: 'admin@example.test',
      ),
    ],
    verify: (bloc) {
      expect(bloc.state.isLocked, isTrue);
      expect(bloc.state.canSubmit, isFalse);
    },
  );

  blocTest<SignInBloc, SignInState>(
    'a lock holds for its own e-mail only, whatever its case',
    build: build,
    seed: () => filled.copyWith(
      status: StateStatus.error(locked),
      failure: locked,
      lockedUntil: blockedUntil,
      lockedEmail: 'admin@example.test',
    ),
    act: (bloc) => bloc
      ..add(const SignInEvent.emailChanged('support@example.test'))
      ..add(const SignInEvent.emailChanged(' Admin@Example.test ')),
    verify: (bloc) {
      expect(bloc.state.isLocked, isTrue);
      final other = bloc.state.copyWith(email: 'support@example.test');
      expect(other.isLocked, isFalse);
      expect(other.canSubmit, isTrue);
      expect(other.visibleFailure, isNull);
    },
  );

  blocTest<SignInBloc, SignInState>(
    'a lockout without an end or with a past end leaves the form enabled',
    setUp: () {
      when(() => useCase(any())).thenAnswer(
        (_) async => const Left(StaffAccountLockedFailure(source: 'test')),
      );
    },
    build: build,
    seed: () => filled,
    act: (bloc) => bloc.add(const SignInEvent.submitted()),
    verify: (bloc) {
      expect(bloc.state.failure, isA<StaffAccountLockedFailure>());
      expect(bloc.state.lockedUntil, isNull);
      expect(bloc.state.isEditable, isTrue);
    },
  );

  blocTest<SignInBloc, SignInState>(
    'a past lockout end does not lock',
    setUp: () => answer(
      Left(
        StaffAccountLockedFailure(
          source: 'test',
          blockedUntil: _now.subtract(const Duration(minutes: 1)),
        ),
      ),
    ),
    build: build,
    seed: () => filled,
    act: (bloc) => bloc.add(const SignInEvent.submitted()),
    verify: (bloc) => expect(bloc.state.lockedUntil, isNull),
  );

  blocTest<SignInBloc, SignInState>(
    'lockExpired clears the lock and its message',
    build: build,
    seed: () => filled.copyWith(
      status: StateStatus.error(locked),
      failure: locked,
      lockedUntil: blockedUntil,
      lockedEmail: 'admin@example.test',
    ),
    act: (bloc) => bloc.add(const SignInEvent.lockExpired()),
    expect: () => [filled],
  );

  blocTest<SignInBloc, SignInState>(
    'lockExpired without a lock does nothing',
    build: build,
    seed: () => filled,
    act: (bloc) => bloc.add(const SignInEvent.lockExpired()),
    expect: () => const <SignInState>[],
  );

  for (final (name, seed) in [
    ('the e-mail is blank', const SignInState(email: '  ', password: 'x')),
    ('the password is empty', const SignInState(email: 'a@example.test')),
    (
      'the form is locked',
      filled.copyWith(
        lockedUntil: _now.add(const Duration(minutes: 1)),
        lockedEmail: 'admin@example.test',
      ),
    ),
    (
      'a request is running',
      filled.copyWith(status: const StateStatus.loading()),
    ),
  ]) {
    blocTest<SignInBloc, SignInState>(
      'does not submit when $name',
      build: build,
      seed: () => seed,
      act: (bloc) => bloc.add(const SignInEvent.submitted()),
      expect: () => const <SignInState>[],
      verify: (_) => verifyNever(() => useCase(any())),
    );
  }

  test('toString of the state and the password event hides the password', () {
    const password = 'admin-demo';
    const state = SignInState(email: 'admin@example.test', password: password);
    const event = SignInEvent.passwordChanged(password);

    expect(state.toString(), isNot(contains(password)));
    expect(state.toString(), contains('admin@example.test'));
    expect(event.toString(), isNot(contains(password)));
    expect(
      const SignInEvent.emailChanged('admin@example.test').toString(),
      contains('admin@example.test'),
    );
  });
}
