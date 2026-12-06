import 'dart:async';

import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/restore_staff_session_use_case.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/sign_out_staff_use_case.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/watch_staff_session_end_use_case.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/staff_fixtures.dart';

class _MockRestore extends Mock implements RestoreStaffSessionUseCase {}

class _MockSignOut extends Mock implements SignOutStaffUseCase {}

class _MockWatchEnd extends Mock implements WatchStaffSessionEndUseCase {}

const _offline = NoConnectionFailure(source: 'test');

void main() {
  late _MockRestore restore;
  late _MockSignOut signOut;
  late _MockWatchEnd watchEnd;
  late StreamController<Either<Failure, StaffSessionEndReason>> ends;

  setUp(() {
    restore = _MockRestore();
    signOut = _MockSignOut();
    watchEnd = _MockWatchEnd();
    ends = StreamController<Either<Failure, StaffSessionEndReason>>.broadcast();
    when(
      () => watchEnd.connect(const NoParams()),
    ).thenAnswer((_) => ends.stream);
    when(watchEnd.disconnect).thenAnswer((_) async {});
    when(
      () => signOut(const NoParams()),
    ).thenAnswer((_) async => const Right(null));
  });

  tearDown(() => ends.close());

  StaffSessionBloc build() => StaffSessionBloc(restore, signOut, watchEnd);

  void answer(Either<Failure, StaffMember?> result) =>
      when(() => restore(const NoParams())).thenAnswer((_) async => result);

  const signedIn = StaffSessionState(
    staff: admin,
    status: StateStatus.success(),
  );

  blocTest<StaffSessionBloc, StaffSessionState>(
    'a check opens the shell with the staff member',
    setUp: () => answer(const Right(admin)),
    build: build,
    act: (bloc) => bloc.add(const StaffSessionEvent.checkRequested()),
    expect: () => [
      const StaffSessionState(status: StateStatus.loading()),
      signedIn,
    ],
  );

  blocTest<StaffSessionBloc, StaffSessionState>(
    'a check without a session opens sign-in',
    setUp: () => answer(const Right(null)),
    build: build,
    act: (bloc) => bloc.add(const StaffSessionEvent.checkRequested()),
    expect: () => [
      const StaffSessionState(status: StateStatus.loading()),
      const StaffSessionState(status: StateStatus.success()),
    ],
  );

  blocTest<StaffSessionBloc, StaffSessionState>(
    'a failed check keeps what it had and shows the error',
    setUp: () => answer(const Left(_offline)),
    build: build,
    seed: () => signedIn,
    act: (bloc) => bloc.add(const StaffSessionEvent.checkRequested()),
    expect: () => [
      const StaffSessionState(staff: admin, status: StateStatus.loading()),
      const StaffSessionState(
        staff: admin,
        status: StateStatus.error(_offline),
      ),
    ],
  );

  blocTest<StaffSessionBloc, StaffSessionState>(
    'an ended session keeps the shell of its staff member',
    setUp: () => answer(
      const Left(
        StaffSessionEndedFailure(
          source: 'test',
          reason: StaffSessionEndReason.idle,
        ),
      ),
    ),
    build: build,
    seed: () => signedIn,
    act: (bloc) => bloc.add(const StaffSessionEvent.checkRequested()),
    skip: 1,
    expect: () => [
      const StaffSessionState(
        status: StateStatus.success(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
    ],
    verify: (bloc) => expect(bloc.state.keepsShell, isTrue),
  );

  blocTest<StaffSessionBloc, StaffSessionState>(
    'a session ended during a request shows sign-in over the shell',
    build: build,
    seed: () => signedIn,
    act: (_) => ends.add(const Right(StaffSessionEndReason.revoked)),
    expect: () => [
      const StaffSessionState(
        status: StateStatus.success(),
        endReason: StaffSessionEndReason.revoked,
        shellOwnerId: 'staff-admin',
      ),
    ],
  );

  blocTest<StaffSessionBloc, StaffSessionState>(
    'signing in again opens the shell and clears the reason',
    setUp: () => answer(const Right(admin)),
    build: build,
    seed: () => const StaffSessionState(
      status: StateStatus.success(),
      endReason: StaffSessionEndReason.idle,
      shellOwnerId: 'staff-admin',
    ),
    act: (bloc) => bloc.add(const StaffSessionEvent.checkRequested()),
    expect: () => [
      const StaffSessionState(
        status: StateStatus.loading(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
      signedIn,
    ],
  );

  // Intended (deferred-work L510): no session cookie means the next sign-in
  // is not a return to the kept shell, so the shell and the reason go.
  blocTest<StaffSessionBloc, StaffSessionState>(
    'a check that finds no session drops the kept shell',
    setUp: () => answer(const Right(null)),
    build: build,
    seed: () => const StaffSessionState(
      status: StateStatus.success(),
      endReason: StaffSessionEndReason.idle,
      shellOwnerId: 'staff-admin',
    ),
    act: (bloc) => bloc.add(const StaffSessionEvent.checkRequested()),
    expect: () => [
      const StaffSessionState(
        status: StateStatus.loading(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
      const StaffSessionState(status: StateStatus.success()),
    ],
    verify: (bloc) => expect(bloc.state.keepsShell, isFalse),
  );

  blocTest<StaffSessionBloc, StaffSessionState>(
    'sign-out drops the session and the shell',
    build: build,
    seed: () => signedIn,
    act: (bloc) => bloc.add(const StaffSessionEvent.signOutRequested()),
    expect: () => [const StaffSessionState(status: StateStatus.success())],
    verify: (_) => verify(() => signOut(const NoParams())).called(1),
  );
}
