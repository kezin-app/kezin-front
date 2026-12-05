import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_refresh_token_invalid_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/failures/staff_session_ended_failure.dart';
import 'package:admin_auth/src/features/staff_session/domain/repositories/staff_session_repository.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/restore_staff_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/staff_fixtures.dart';

class _MockRepository extends Mock implements StaffSessionRepository {}

const _offline = NoConnectionFailure(source: 'test');
const _idle = StaffSessionEndedFailure(
  source: 'test',
  reason: StaffSessionEndReason.idle,
);

void main() {
  late _MockRepository repository;
  late RestoreStaffSessionUseCase useCase;

  setUpAll(() => registerFallbackValue(StaffSessionEndReason.idle));

  setUp(() {
    repository = _MockRepository();
    useCase = RestoreStaffSessionUseCase(repository);
    when(() => repository.lastEndReason).thenReturn(const Right(null));
    when(() => repository.endSession(any())).thenReturn(const Right(unit));
  });

  Future<Either<Failure, StaffMember?>> restore() => useCase(const NoParams());

  test('a page load refreshes with the cookie, then reads auth/me', () async {
    var token = null as String?;
    when(() => repository.accessToken).thenAnswer((_) => Right(token));
    when(repository.refresh).thenAnswer((_) async {
      token = 'access-1';
      return const Right(moderator);
    });
    when(repository.currentStaff).thenAnswer((_) async => const Right(admin));

    expect(await restore(), const Right<Failure, StaffMember?>(admin));
    verifyInOrder([repository.refresh, repository.currentStaff]);
  });

  test('a held token skips the refresh (after sign-in)', () async {
    when(() => repository.accessToken).thenReturn(const Right('access-1'));
    when(repository.currentStaff).thenAnswer((_) async => const Right(admin));

    expect(await restore(), const Right<Failure, StaffMember?>(admin));
    verifyNever(repository.refresh);
  });

  test('no valid cookie means nobody is signed in', () async {
    when(() => repository.accessToken).thenReturn(const Right(null));
    when(repository.refresh).thenAnswer(
      (_) async => const Left(StaffRefreshTokenInvalidFailure(source: 'test')),
    );

    expect(await restore(), const Right<Failure, StaffMember?>(null));
    verifyNever(repository.currentStaff);
  });

  test('an ended session on refresh keeps its reason', () async {
    when(() => repository.accessToken).thenReturn(const Right(null));
    when(repository.refresh).thenAnswer((_) async => const Left(_idle));

    expect(await restore(), const Left<Failure, StaffMember?>(_idle));
    verify(() => repository.endSession(StaffSessionEndReason.idle)).called(1);
  });

  test('a transport failure on refresh can be retried', () async {
    when(() => repository.accessToken).thenReturn(const Right(null));
    when(repository.refresh).thenAnswer((_) async => const Left(_offline));

    expect(await restore(), const Left<Failure, StaffMember?>(_offline));
    verifyNever(() => repository.endSession(any()));
  });

  test('an ended session on auth/me ends it', () async {
    when(() => repository.accessToken).thenReturn(const Right('access-1'));
    when(repository.currentStaff).thenAnswer((_) async => const Left(_idle));

    expect(await restore(), const Left<Failure, StaffMember?>(_idle));
    verify(() => repository.endSession(StaffSessionEndReason.idle)).called(1);
  });

  test('auth/me failing after its 401 renewal ended the session', () async {
    var token = 'access-1' as String?;
    when(() => repository.accessToken).thenAnswer((_) => Right(token));
    when(
      () => repository.lastEndReason,
    ).thenReturn(const Right(StaffSessionEndReason.revoked));
    when(repository.currentStaff).thenAnswer((_) async {
      token = null;
      return const Left(RequestFailedFailure(source: 'test'));
    });

    final result = await restore();

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<StaffSessionEndedFailure>().having(
        (failure) => failure.reason,
        'reason',
        StaffSessionEndReason.revoked,
      ),
    );
  });

  test('auth/me offline keeps the session and can be retried', () async {
    when(() => repository.accessToken).thenReturn(const Right('access-1'));
    when(
      repository.currentStaff,
    ).thenAnswer((_) async => const Left(_offline));

    expect(await restore(), const Left<Failure, StaffMember?>(_offline));
    verifyNever(() => repository.endSession(any()));
  });
}
