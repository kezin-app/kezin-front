// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/staff_accounts/data/datasources/staff_account_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the staff-account operations
/// (tests only) (BRQ-13 4.2, 4.3,
/// A17, R11, D-10, D-33). Only the super admin is let in (`FORBIDDEN`
/// otherwise). It plays the server's rules: an e-mail used twice is
/// `ADMIN_STAFF_EMAIL_TAKEN`, an emergency account with another role than super
/// admin `ADMIN_STAFF_EMERGENCY_ROLE_INVALID`, changing or disabling one's own
/// account `ADMIN_STAFF_SELF_CHANGE_FORBIDDEN`, demoting or disabling the last
/// active super admin `ADMIN_STAFF_LAST_SUPER_ADMIN`, an unknown member
/// `ADMIN_STAFF_NOT_FOUND`. A new setup link makes the account `invited`; links
/// are never stored. The signed-in member is the first super admin of the list;
/// there is no MFA.
class FakeStaffAccountRemoteDataSource implements StaffAccountRemoteDataSource {
  FakeStaffAccountRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        session,
        DateTime.now,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeStaffAccountRemoteDataSource.withClock(
    this._session,
    this._now, {
    this.delay = Duration.zero,
  });

  final AdminStaffSessionContract _session;
  final DateTime Function() _now;
  final Duration delay;

  List<AdminStaffAccount>? _accounts;
  var _sequence = 0;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'staff_accounts.list';
  static const createOp = 'staff_accounts.create';
  static const changeRoleOp = 'staff_accounts.change_role';
  static const disableOp = 'staff_accounts.disable';
  static const enableOp = 'staff_accounts.enable';
  static const revokeSessionsOp = 'staff_accounts.revoke_sessions';
  static const reissueSetupLinkOp = 'staff_accounts.reissue_setup_link';

  /// The one-time link host of the fake.
  static const setupUrlPrefix = 'https://admin.example.test/setup?token=';

  @override
  Future<AdminStaffAccountPageResponse> list({
    required int page,
    required int limit,
  }) async {
    await _wait(listOp);
    _requireSuperAdmin();
    final all = [..._load()]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final pages = all.isEmpty ? 1 : (all.length / limit).ceil();
    return AdminStaffAccountPageResponse(
      items: all.skip((page - 1) * limit).take(limit).toList(),
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: all.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminStaffAccountCreatedResponse> create(
    AdminStaffAccountCreateRequest body,
  ) async {
    await _wait(createOp);
    _requireSuperAdmin();
    final accounts = _load();
    if (body.isEmergency && body.role != StaffRole.superAdmin) {
      throw _error(422, 'ADMIN_STAFF_EMERGENCY_ROLE_INVALID');
    }
    final taken = accounts.any(
      (a) => a.email.toLowerCase() == body.email.toLowerCase(),
    );
    if (taken) throw _error(409, 'ADMIN_STAFF_EMAIL_TAKEN');
    final account = AdminStaffAccount(
      userId: 'staff-new-${++_sequence}',
      displayName: body.displayName,
      email: body.email,
      role: body.role,
      isEmergency: body.isEmergency,
      accountState: AdminStaffAccountAccountState.invited,
      lastSignInAt: null,
      createdAt: _now().toUtc(),
    );
    accounts.add(account);
    return AdminStaffAccountCreatedResponse(
      account: account,
      setup: _link(),
    );
  }

  @override
  Future<AdminStaffAccount> changeRole({
    required String userId,
    required StaffRole role,
    required String reason,
  }) async {
    await _wait(changeRoleOp);
    final account = _target(userId, self: true);
    if (account.role == StaffRole.superAdmin &&
        role != StaffRole.superAdmin &&
        _isLastSuperAdmin(account)) {
      throw _error(409, 'ADMIN_STAFF_LAST_SUPER_ADMIN');
    }
    return _replace(
      account,
      role: role,
      isEmergency: role == StaffRole.superAdmin && account.isEmergency,
    );
  }

  @override
  Future<AdminStaffAccount> disable({
    required String userId,
    required String reason,
  }) async {
    await _wait(disableOp);
    final account = _target(userId, self: true);
    if (account.role == StaffRole.superAdmin && _isLastSuperAdmin(account)) {
      throw _error(409, 'ADMIN_STAFF_LAST_SUPER_ADMIN');
    }
    return _replace(
      account,
      state: AdminStaffAccountAccountState.disabled,
    );
  }

  @override
  Future<AdminStaffAccount> enable({
    required String userId,
    required String reason,
  }) async {
    await _wait(enableOp);
    final account = _target(userId);
    return _replace(account, state: AdminStaffAccountAccountState.active);
  }

  @override
  Future<AdminStaffSessionRevocationResponse> revokeSessions({
    required String userId,
    required String reason,
  }) async {
    await _wait(revokeSessionsOp);
    _target(userId);
    return const AdminStaffSessionRevocationResponse(revokedSessions: 2);
  }

  @override
  Future<AdminStaffSetupLinkResponse> reissueSetupLink({
    required String userId,
    required String reason,
  }) async {
    await _wait(reissueSetupLinkOp);
    final account = _target(userId);
    // A disabled account stays disabled (D-33).
    if (account.accountState != AdminStaffAccountAccountState.disabled) {
      _replace(account, state: AdminStaffAccountAccountState.invited);
    }
    return _link();
  }

  AdminStaffSetupLinkResponse _link() => AdminStaffSetupLinkResponse(
    setupUrl: '$setupUrlPrefix${'t${++_sequence}'.padRight(24, 'x')}',
    expiresAt: _now().toUtc().add(const Duration(hours: 72)),
  );

  bool _isLastSuperAdmin(AdminStaffAccount account) => !_load().any(
    (a) =>
        a.userId != account.userId &&
        a.role == StaffRole.superAdmin &&
        a.accountState == AdminStaffAccountAccountState.active,
  );

  AdminStaffAccount _target(String userId, {bool self = false}) {
    _requireSuperAdmin();
    if (self && userId == _session.currentStaff?.userId) {
      throw _error(409, 'ADMIN_STAFF_SELF_CHANGE_FORBIDDEN');
    }
    for (final account in _load()) {
      if (account.userId == userId) return account;
    }
    throw _error(404, 'ADMIN_STAFF_NOT_FOUND');
  }

  AdminStaffAccount _replace(
    AdminStaffAccount account, {
    StaffRole? role,
    bool? isEmergency,
    AdminStaffAccountAccountState? state,
  }) {
    final next = AdminStaffAccount(
      userId: account.userId,
      displayName: account.displayName,
      email: account.email,
      role: role ?? account.role,
      isEmergency: isEmergency ?? account.isEmergency,
      accountState: state ?? account.accountState,
      lastSignInAt: account.lastSignInAt,
      createdAt: account.createdAt,
    );
    final accounts = _load();
    accounts[accounts.indexWhere((a) => a.userId == account.userId)] = next;
    return next;
  }

  void _requireSuperAdmin() {
    final staff = _session.currentStaff;
    if (staff == null) throw _error(401, 'UNAUTHORIZED');
    if (staff.role != AdminStaffRole.superAdmin) throw _error(403, 'FORBIDDEN');
  }

  List<AdminStaffAccount> _load() => _accounts ??= _seed();

  List<AdminStaffAccount> _seed() {
    final now = _now().toUtc();
    final staff = _session.currentStaff;
    AdminStaffAccount account(
      String id,
      String name,
      String email,
      StaffRole role, {
      AdminStaffAccountAccountState state =
          AdminStaffAccountAccountState.active,
      bool emergency = false,
      int createdDays = 60,
      int? signedInHours = 3,
    }) => AdminStaffAccount(
      userId: id,
      displayName: name,
      email: email,
      role: role,
      isEmergency: emergency,
      accountState: state,
      lastSignInAt: signedInHours == null
          ? null
          : now.subtract(Duration(hours: signedInHours)),
      createdAt: now.subtract(Duration(days: createdDays)),
    );
    return [
      account(
        staff?.userId ?? 'staff-self',
        staff?.displayName ?? 'Super Admin',
        staff?.email ?? 'super@example.test',
        StaffRole.superAdmin,
        createdDays: 120,
        signedInHours: 0,
      ),
      account(
        'staff-emergency',
        'Emergency admin',
        'emergency@example.test',
        StaffRole.superAdmin,
        emergency: true,
        createdDays: 110,
        signedInHours: null,
      ),
      account('staff-admin', 'Admin A.', 'admin@example.test', StaffRole.admin),
      account(
        'staff-moderator',
        'Moderator M.',
        'moderator@example.test',
        StaffRole.moderator,
        createdDays: 40,
        signedInHours: 26,
      ),
      account(
        'staff-support',
        'Support S.',
        'support@example.test',
        StaffRole.support,
        state: AdminStaffAccountAccountState.locked,
        createdDays: 30,
        signedInHours: 72,
      ),
      account(
        'staff-new-hire',
        'New hire',
        'newhire@example.test',
        StaffRole.moderator,
        state: AdminStaffAccountAccountState.invited,
        createdDays: 2,
        signedInHours: null,
      ),
      account(
        'staff-former',
        'Former S.',
        'former@example.test',
        StaffRole.support,
        state: AdminStaffAccountAccountState.disabled,
        createdDays: 90,
        signedInHours: 500,
      ),
    ];
  }

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  DioException _error(int status, String code) => fakeAdminApiError(
    path: '/v1/admin/staff-accounts',
    method: 'POST',
    statusCode: status,
    errorCode: code,
  );
}
