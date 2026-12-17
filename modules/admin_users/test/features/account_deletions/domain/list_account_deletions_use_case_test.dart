import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:admin_users/src/features/account_deletions/domain/repositories/account_deletion_repository.dart';
import 'package:admin_users/src/features/account_deletions/domain/usecases/list_account_deletions_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockRepository extends Mock implements AccountDeletionRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 's',
  email: 's@example.test',
  displayName: 'S',
  role: role,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(
      () => repository.list(page: any(named: 'page')),
    ).thenAnswer(
      (_) async => const Right(
        AccountDeletionPage(items: [], page: 1, totalPages: 1, totalItems: 0),
      ),
    );
  });

  test('super admin, admin and support read the monitor', () async {
    for (final role in [
      AdminStaffRole.superAdmin,
      AdminStaffRole.admin,
      AdminStaffRole.support,
    ]) {
      when(() => session.currentStaff).thenReturn(_staff(role));
      final result = await ListAccountDeletionsUseCase(repository, session)(1);
      expect(result.isRight(), isTrue, reason: role.name);
    }
  });

  test('a moderator is refused without a request', () async {
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    final result = await ListAccountDeletionsUseCase(repository, session)(1);
    expect(
      result.fold((f) => (f as AdminApiFailure).errorCode, (_) => ''),
      'FORBIDDEN',
    );
    verifyNever(() => repository.list(page: any(named: 'page')));
  });
}
