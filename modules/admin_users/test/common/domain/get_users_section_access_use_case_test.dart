import 'package:admin_users/src/common/domain/entities/users_section_access.dart';
import 'package:admin_users/src/common/domain/usecases/get_users_section_access_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

void main() {
  const none = UsersSectionAccess();
  const deletions = UsersSectionAccess(canSeeDeletions: true);
  const all = UsersSectionAccess(
    canSeeDeletions: true,
    canSeeStaffAccounts: true,
  );

  for (final (role, access) in [
    (AdminStaffRole.superAdmin, all),
    (AdminStaffRole.admin, deletions),
    (AdminStaffRole.support, deletions),
    (AdminStaffRole.moderator, none),
    (null, none),
  ]) {
    test('the access of ${role?.name ?? 'nobody'}', () {
      final session = _MockSession();
      when(() => session.currentStaff).thenReturn(
        role == null
            ? null
            : AdminCurrentStaff(
                userId: 'staff-1',
                email: 'staff@example.test',
                displayName: 'Staff',
                role: role,
              ),
      );

      expect(GetUsersSectionAccessUseCase(session)(), access);
    });
  }
}
