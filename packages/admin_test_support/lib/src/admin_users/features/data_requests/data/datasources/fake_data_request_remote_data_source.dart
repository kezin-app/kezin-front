// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/data_requests/data/datasources/data_request_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the data-subject request operations
/// (tests only). It plays the
/// server (BRQ-13 S3 step 3, A12, D-11, Q-ADMIN-USERS-2): a request is
/// registered only for an account with a phone (`ADMIN_DSR_PHONE_MISSING`
/// otherwise, user 25 has none) and only when none is open
/// (`ADMIN_DSR_ALREADY_OPEN`); the code is [code] (the real server texts a
/// random one); five wrong codes or 30 minutes reject the request for good
/// (`ADMIN_DSR_VERIFICATION_EXPIRED`); only a verified one is executed, with
/// the due date counted in working days. User 2 has one executed export and one
/// rejected request; the others none. Only Admin and Super admin register,
/// verify and execute; Support and others read.
class FakeDataRequestRemoteDataSource implements DataRequestRemoteDataSource {
  FakeDataRequestRemoteDataSource(
    AdminStaffSessionContract session,
    FakeUsersStore store,
  ) : this.withClock(
        session,
        DateTime.now,
        delay: const Duration(milliseconds: 300),
        store: store,
      );

  @visibleForTesting
  FakeDataRequestRemoteDataSource.withClock(
    this._session,
    this._now, {
    this.delay = Duration.zero,
    FakeUsersStore? store,
  }) : _store = store ?? FakeUsersStore.withClock(_now);

  final FakeUsersStore _store;

  final AdminStaffSessionContract _session;
  final DateTime Function() _now;
  final Duration delay;

  /// The code of every request in the fake.
  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'data_requests.list';
  static const createOp = 'data_requests.create';
  static const verifyOp = 'data_requests.verify';
  static const executeOp = 'data_requests.execute';

  static const code = '123456';
  static const maxWrongCodes = 5;
  static const codeMinutes = 30;
  static const exportWorkingDays = 10;
  static const deletionWorkingDays = 15;

  final Map<String, List<AdminDataSubjectRequestResponse>> _byUser = {};
  final Map<String, int> _wrongCodes = {};
  var _sequence = 0;

  @override
  Future<AdminDataSubjectRequestPageResponse> list({
    required String userId,
    required int page,
    required int limit,
  }) async {
    await _wait(listOp);
    _requireStaff(userId, write: false);
    _requireUser(userId);
    final all = [..._seeded(userId)]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final first = (page - 1) * limit;
    final items = all.skip(first).take(limit).toList();
    final pages = all.isEmpty ? 1 : (all.length / limit).ceil();
    return AdminDataSubjectRequestPageResponse(
      items: items,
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
  Future<AdminDataSubjectRequestResponse> create({
    required String userId,
    required AdminDataSubjectRequestCreateRequest body,
  }) async {
    await _wait(createOp);
    final staff = _requireStaff(userId, write: true);
    final number = _requireUser(userId);
    final user = FakeUserSeed.seed(_now())[number - 1];
    if (user.phone == null) {
      throw _error(userId, 'POST', 409, 'ADMIN_DSR_PHONE_MISSING');
    }
    final open = _seeded(userId).any(
      (r) =>
          r.status == AdminDataSubjectRequestStatus.awaitingVerification ||
          r.status == AdminDataSubjectRequestStatus.verified,
    );
    if (open) throw _error(userId, 'POST', 409, 'ADMIN_DSR_ALREADY_OPEN');
    final now = _now().toUtc();
    final request = AdminDataSubjectRequestResponse(
      requestId: _nextId(),
      userId: userId,
      kind: body.kind,
      status: AdminDataSubjectRequestStatus.awaitingVerification,
      receivedVia: AdminDataSubjectRequestResponseReceivedVia.fromJson(
        body.receivedVia.value,
      ),
      receivedAt: body.receivedAt,
      note: body.note,
      verificationSentAt: now,
      verificationExpiresAt: now.add(const Duration(minutes: codeMinutes)),
      verifiedAt: null,
      executedAt: null,
      dueOn: null,
      exportId: null,
      deletionId: null,
      createdBy: staff,
      createdAt: now,
    );
    _seeded(userId).add(request);
    return request;
  }

  @override
  Future<AdminDataSubjectRequestResponse> verify({
    required String userId,
    required String requestId,
    required String code,
  }) async {
    await _wait(verifyOp);
    _requireStaff(userId, write: true);
    final request = _find(userId, requestId);
    if (request.status != AdminDataSubjectRequestStatus.awaitingVerification) {
      throw _error(userId, 'POST', 409, 'ADMIN_DSR_INVALID_STATE');
    }
    final now = _now().toUtc();
    final expires = request.verificationExpiresAt;
    if (expires != null && !now.isBefore(expires)) {
      _replace(
        userId,
        _copy(request, status: AdminDataSubjectRequestStatus.rejected),
      );
      throw _error(userId, 'POST', 410, 'ADMIN_DSR_VERIFICATION_EXPIRED');
    }
    if (code != FakeDataRequestRemoteDataSource.code) {
      final wrong = (_wrongCodes[requestId] ?? 0) + 1;
      _wrongCodes[requestId] = wrong;
      if (wrong >= maxWrongCodes) {
        _replace(
          userId,
          _copy(request, status: AdminDataSubjectRequestStatus.rejected),
        );
      }
      throw _error(userId, 'POST', 400, 'OTP_CODE_INVALID');
    }
    final verified = _copy(
      request,
      status: AdminDataSubjectRequestStatus.verified,
      verifiedAt: now,
    );
    _replace(userId, verified);
    return verified;
  }

  @override
  Future<AdminDataSubjectRequestResponse> execute({
    required String userId,
    required String requestId,
  }) async {
    await _wait(executeOp);
    final staff = _requireStaff(userId, write: true);
    final request = _find(userId, requestId);
    if (request.status == AdminDataSubjectRequestStatus.awaitingVerification) {
      throw _error(userId, 'POST', 409, 'ADMIN_DSR_NOT_VERIFIED');
    }
    if (request.status != AdminDataSubjectRequestStatus.verified) {
      throw _error(userId, 'POST', 409, 'ADMIN_DSR_INVALID_STATE');
    }
    final now = _now().toUtc();
    final deletion = request.kind == AdminDataSubjectRequestKind.deletion;
    final dueOn = _dateOf(
      _addWorkingDays(now, deletion ? deletionWorkingDays : exportWorkingDays),
    );
    final done = _copy(
      request,
      status: AdminDataSubjectRequestStatus.executed,
      executedAt: now,
      dueOn: dueOn,
      exportId: deletion ? null : _nextId(),
      deletionId: deletion ? _store.startDeletion(userId, dueOn, staff) : null,
    );
    _replace(userId, done);
    return done;
  }

  List<AdminDataSubjectRequestResponse> _seeded(String userId) =>
      _byUser.putIfAbsent(userId, () {
        if (userId != FakeUserSeed.idOf(2)) return [];
        final now = _now().toUtc();
        const staff = AdminStaffRef(
          userId: 'staff-1',
          displayName: 'Admin A.',
          role: AdminUserRole.admin,
        );
        return [
          AdminDataSubjectRequestResponse(
            requestId: 'seed-export',
            userId: userId,
            kind: AdminDataSubjectRequestKind.export2,
            status: AdminDataSubjectRequestStatus.executed,
            receivedVia: AdminDataSubjectRequestResponseReceivedVia.email,
            receivedAt: now.subtract(const Duration(days: 20)),
            note: null,
            verificationSentAt: now.subtract(const Duration(days: 20)),
            verificationExpiresAt: now.subtract(const Duration(days: 20)),
            verifiedAt: now.subtract(const Duration(days: 20)),
            executedAt: now.subtract(const Duration(days: 20)),
            dueOn: _dateOf(
              _addWorkingDays(
                now.subtract(const Duration(days: 20)),
                exportWorkingDays,
              ),
            ),
            exportId: 'seed-export-job',
            deletionId: null,
            createdBy: staff,
            createdAt: now.subtract(const Duration(days: 20)),
          ),
          AdminDataSubjectRequestResponse(
            requestId: 'seed-rejected',
            userId: userId,
            kind: AdminDataSubjectRequestKind.deletion,
            status: AdminDataSubjectRequestStatus.rejected,
            receivedVia: AdminDataSubjectRequestResponseReceivedVia.letter,
            receivedAt: now.subtract(const Duration(days: 40)),
            note: 'Letter of 12 October',
            verificationSentAt: now.subtract(const Duration(days: 40)),
            verificationExpiresAt: now.subtract(const Duration(days: 40)),
            verifiedAt: null,
            executedAt: null,
            dueOn: null,
            exportId: null,
            deletionId: null,
            createdBy: staff,
            createdAt: now.subtract(const Duration(days: 40)),
          ),
        ];
      });

  AdminDataSubjectRequestResponse _find(String userId, String requestId) {
    _requireUser(userId);
    for (final request in _seeded(userId)) {
      if (request.requestId == requestId) return request;
    }
    throw _error(userId, 'POST', 404, 'ADMIN_DSR_NOT_FOUND');
  }

  void _replace(String userId, AdminDataSubjectRequestResponse next) {
    final list = _seeded(userId);
    final index = list.indexWhere((r) => r.requestId == next.requestId);
    list[index] = next;
  }

  AdminDataSubjectRequestResponse _copy(
    AdminDataSubjectRequestResponse r, {
    AdminDataSubjectRequestStatus? status,
    DateTime? verifiedAt,
    DateTime? executedAt,
    String? dueOn,
    String? exportId,
    String? deletionId,
  }) => AdminDataSubjectRequestResponse(
    requestId: r.requestId,
    userId: r.userId,
    kind: r.kind,
    status: status ?? r.status,
    receivedVia: r.receivedVia,
    receivedAt: r.receivedAt,
    note: r.note,
    verificationSentAt: r.verificationSentAt,
    verificationExpiresAt: r.verificationExpiresAt,
    verifiedAt: verifiedAt ?? r.verifiedAt,
    executedAt: executedAt ?? r.executedAt,
    dueOn: dueOn ?? r.dueOn,
    exportId: exportId ?? r.exportId,
    deletionId: deletionId ?? r.deletionId,
    createdBy: r.createdBy,
    createdAt: r.createdAt,
  );

  AdminStaffRef _requireStaff(String userId, {required bool write}) {
    final staff = _session.currentStaff;
    if (staff == null) throw _error(userId, 'GET', 401, 'UNAUTHORIZED');
    final role = staff.role;
    final allowed = write
        ? role == AdminStaffRole.admin || role == AdminStaffRole.superAdmin
        : role != AdminStaffRole.moderator;
    if (!allowed) throw _error(userId, 'GET', 403, 'FORBIDDEN');
    return AdminStaffRef(
      userId: staff.userId,
      displayName: staff.displayName,
      role: role == AdminStaffRole.superAdmin
          ? AdminUserRole.superAdmin
          : AdminUserRole.admin,
    );
  }

  int _requireUser(String userId) {
    for (var i = 1; i <= 26; i++) {
      if (FakeUserSeed.idOf(i) == userId) return i;
    }
    throw _error(userId, 'GET', 404, 'USER_NOT_FOUND');
  }

  Future<void> _wait(String operation) async {
    await FakeCallControl.instance.enter(operation);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }

  String _nextId() => 'dsr-${++_sequence}';

  /// The working days (Monday to Friday) after [from]; the server also
  /// skips public holidays, which this stand-in does not.
  static DateTime _addWorkingDays(DateTime from, int days) {
    var date = from.toUtc();
    var left = days;
    while (left > 0) {
      date = date.add(const Duration(days: 1));
      if (date.weekday != DateTime.saturday &&
          date.weekday != DateTime.sunday) {
        left--;
      }
    }
    return date;
  }

  static String _dateOf(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  DioException _error(String userId, String method, int status, String code) =>
      fakeAdminApiError(
        path: '/v1/admin/users/$userId/data-subject-requests',
        method: method,
        statusCode: status,
        errorCode: code,
      );
}
