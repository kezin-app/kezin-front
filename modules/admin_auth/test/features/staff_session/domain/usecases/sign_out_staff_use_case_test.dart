import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/sign_out_staff_use_case.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/watch_staff_session_end_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements StaffSessionRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('sign-out goes through the repository', () async {
    when(repository.signOut).thenAnswer((_) async => const Right(unit));

    final result = await SignOutStaffUseCase(repository)(const NoParams());

    expect(result.isRight(), isTrue);
    verify(repository.signOut).called(1);
  });

  test('session ends come from the repository', () {
    when(
      () => repository.sessionEnded,
    ).thenAnswer((_) => Stream.value(const Right(StaffSessionEndReason.idle)));

    expect(
      WatchStaffSessionEndUseCase(repository).connect(const NoParams()),
      emits(
        const Right<Failure, StaffSessionEndReason>(StaffSessionEndReason.idle),
      ),
    );
  });
}
