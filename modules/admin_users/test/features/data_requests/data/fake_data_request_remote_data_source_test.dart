import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/features/data_requests/data/datasources/fake_data_request_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

String? _code(Object? error) {
  if (error is! DioException) return null;
  final data = error.response?.data as Map<String, Object?>?;
  final details = data?['details'] as Map<String, Object?>?;
  return details?['error_code'] as String?;
}

Future<String?> _failure(Future<Object?> Function() call) async {
  try {
    await call();
  } on DioException catch (e) {
    return _code(e);
  }
  return null;
}

void main() {
  late _MockSession session;
  late DateTime now;
  late FakeDataRequestRemoteDataSource source;
  final user = FakeUserSeed.idOf(5);

  setUp(() {
    session = _MockSession();
    now = DateTime.utc(2026, 12, 1, 9); // a Tuesday
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 's',
        email: 's@example.test',
        displayName: 'Admin A.',
        role: AdminStaffRole.admin,
      ),
    );
    source = FakeDataRequestRemoteDataSource.withClock(session, () => now);
  });

  Future<AdminDataSubjectRequestResponse> create({
    AdminDataSubjectRequestKind kind = AdminDataSubjectRequestKind.export2,
    String? userId,
  }) => source.create(
    userId: userId ?? user,
    body: AdminDataSubjectRequestCreateRequest(
      kind: kind,
      receivedVia: AdminDataSubjectRequestCreateRequestReceivedVia.email,
      receivedAt: now,
      note: null,
    ),
  );

  test('an account without a phone cannot be verified this way', () async {
    expect(
      await _failure(() => create(userId: FakeUserSeed.idOf(25))),
      'ADMIN_DSR_PHONE_MISSING',
    );
  });

  test('a second open request is refused', () async {
    await create();
    expect(await _failure(create), 'ADMIN_DSR_ALREADY_OPEN');
  });

  test('five wrong codes reject the request for good', () async {
    final request = await create();
    for (var i = 0; i < 5; i++) {
      expect(
        await _failure(
          () => source.verify(
            userId: user,
            requestId: request.requestId,
            code: '000000',
          ),
        ),
        'OTP_CODE_INVALID',
      );
    }
    expect(
      await _failure(
        () => source.verify(
          userId: user,
          requestId: request.requestId,
          code: FakeDataRequestRemoteDataSource.code,
        ),
      ),
      'ADMIN_DSR_INVALID_STATE',
    );
    expect(
      await _failure(
        () => source.execute(userId: user, requestId: request.requestId),
      ),
      'ADMIN_DSR_INVALID_STATE',
    );
  });

  test('30 minutes reject the request', () async {
    final request = await create();
    now = now.add(const Duration(minutes: 31));
    expect(
      await _failure(
        () => source.verify(
          userId: user,
          requestId: request.requestId,
          code: FakeDataRequestRemoteDataSource.code,
        ),
      ),
      'ADMIN_DSR_VERIFICATION_EXPIRED',
    );
  });

  test('execution needs verification and counts working days', () async {
    final request = await create(kind: AdminDataSubjectRequestKind.deletion);
    expect(
      await _failure(
        () => source.execute(userId: user, requestId: request.requestId),
      ),
      'ADMIN_DSR_NOT_VERIFIED',
    );
    await source.verify(
      userId: user,
      requestId: request.requestId,
      code: FakeDataRequestRemoteDataSource.code,
    );
    final done = await source.execute(
      userId: user,
      requestId: request.requestId,
    );
    expect(done.status, AdminDataSubjectRequestStatus.executed);
    // 15 working days after Tuesday 1 December 2026.
    expect(done.dueOn, '2026-12-22');
    expect(done.deletionId, isNotNull);
  });

  test('a moderator cannot read the requests', () async {
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 's',
        email: 's@example.test',
        displayName: 'M',
        role: AdminStaffRole.moderator,
      ),
    );
    expect(
      await _failure(() => source.list(userId: user, page: 1, limit: 20)),
      'FORBIDDEN',
    );
  });
}
