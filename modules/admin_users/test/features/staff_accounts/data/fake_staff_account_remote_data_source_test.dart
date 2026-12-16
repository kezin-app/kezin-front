import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_users/features/staff_accounts/data/datasources/fake_staff_account_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

Future<String?> _failure(Future<Object?> Function() call) async {
  try {
    await call();
  } on DioException catch (e) {
    final data = e.response?.data as Map<String, Object?>?;
    return (data?['details'] as Map<String, Object?>?)?['error_code']
        as String?;
  }
  return null;
}

void main() {
  late _MockSession session;
  late FakeStaffAccountRemoteDataSource source;

  setUp(() {
    session = _MockSession();
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'me',
        email: 'me@example.test',
        displayName: 'Me',
        role: AdminStaffRole.superAdmin,
      ),
    );
    source = FakeStaffAccountRemoteDataSource.withClock(
      session,
      () => DateTime.utc(2026, 12),
    );
  });

  AdminStaffAccountCreateRequest request({
    String email = 'new@example.test',
    StaffRole role = StaffRole.moderator,
    bool emergency = false,
  }) => AdminStaffAccountCreateRequest(
    email: email,
    displayName: 'New Member',
    role: role,
    isEmergency: emergency,
  );

  test('create returns an invited account and a 72-hour link', () async {
    final created = await source.create(request());
    expect(created.account.accountState, AdminStaffAccountAccountState.invited);
    expect(
      created.setup.setupUrl,
      startsWith('https://admin.example.test/setup'),
    );
    expect(
      created.setup.expiresAt,
      DateTime.utc(2026, 12).add(const Duration(hours: 72)),
    );
    final list = await source.list(page: 1, limit: 20);
    expect(list.items.any((a) => a.email == 'new@example.test'), isTrue);
  });

  test('e-mail taken and emergency role rules', () async {
    expect(
      await _failure(() => source.create(request(email: 'admin@example.test'))),
      'ADMIN_STAFF_EMAIL_TAKEN',
    );
    expect(
      await _failure(() => source.create(request(emergency: true))),
      'ADMIN_STAFF_EMERGENCY_ROLE_INVALID',
    );
  });

  test("one's own account and the last super admin are protected", () async {
    expect(
      await _failure(() => source.disable(userId: 'me', reason: 'reason')),
      'ADMIN_STAFF_SELF_CHANGE_FORBIDDEN',
    );
    // The emergency account is the only other super admin; disable it, then
    // the last active one cannot be demoted.
    await source.disable(userId: 'staff-emergency', reason: 'reason');
    expect(
      await _failure(
        () => source.changeRole(
          userId: 'me',
          role: StaffRole.admin,
          reason: 'reason',
        ),
      ),
      'ADMIN_STAFF_SELF_CHANGE_FORBIDDEN',
    );
  });

  test('change role, disable, enable and sign out update the list', () async {
    final changed = await source.changeRole(
      userId: 'staff-admin',
      role: StaffRole.support,
      reason: 'reason',
    );
    expect(changed.role, StaffRole.support);
    final disabled = await source.disable(
      userId: 'staff-moderator',
      reason: 'reason',
    );
    expect(disabled.accountState, AdminStaffAccountAccountState.disabled);
    final enabled = await source.enable(
      userId: 'staff-moderator',
      reason: 'reason',
    );
    expect(enabled.accountState, AdminStaffAccountAccountState.active);
    expect(
      (await source.revokeSessions(
        userId: 'staff-admin',
        reason: 'reason',
      )).revokedSessions,
      greaterThan(0),
    );
  });

  test('a new link makes the account invited, a disabled one stays', () async {
    await source.reissueSetupLink(userId: 'staff-admin', reason: 'reason');
    await source.reissueSetupLink(userId: 'staff-former', reason: 'reason');
    final list = await source.list(page: 1, limit: 20);
    AdminStaffAccountAccountState stateOf(String id) =>
        list.items.firstWhere((a) => a.userId == id).accountState;
    expect(stateOf('staff-admin'), AdminStaffAccountAccountState.invited);
    expect(stateOf('staff-former'), AdminStaffAccountAccountState.disabled);
  });

  test('only the super admin is let in', () async {
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'a',
        email: 'a@example.test',
        displayName: 'A',
        role: AdminStaffRole.admin,
      ),
    );
    expect(
      await _failure(() => source.list(page: 1, limit: 20)),
      'FORBIDDEN',
    );
  });
}
