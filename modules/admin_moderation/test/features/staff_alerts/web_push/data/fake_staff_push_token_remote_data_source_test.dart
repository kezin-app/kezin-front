import 'package:admin_test_support/src/admin_moderation/features/staff_alerts/web_push/data/datasources/fake_staff_push_token_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

class _Session implements AdminStaffSessionContract {
  AdminCurrentStaff? staff;

  @override
  AdminCurrentStaff? get currentStaff => staff;

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges =>
      const Stream<AdminCurrentStaff?>.empty();
}

AdminCurrentStaff _staff(String id) => AdminCurrentStaff(
  userId: id,
  email: '$id@example.test',
  displayName: id,
  role: AdminStaffRole.moderator,
);

void main() {
  late _Session session;
  late FakeStaffPushTokenRemoteDataSource source;

  setUp(() {
    session = _Session()..staff = _staff('a');
    source = FakeStaffPushTokenRemoteDataSource(session);
  });

  test('registers one token per staff member', () async {
    await source.register('t1');
    await source.register('t2');
    expect(source.tokenOf('a'), 't2');
  });

  test('a token held by another member moves to the caller', () async {
    await source.register('t1');
    session.staff = _staff('b');
    await source.register('t1');
    expect(source.tokenOf('a'), isNull);
    expect(source.tokenOf('b'), 't1');
  });

  test('a blank token is PUSH_TOKEN_INVALID (422)', () async {
    await expectLater(
      source.register('  '),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          422,
        ),
      ),
    );
  });

  test('unregister removes the token and is idempotent', () async {
    await source.register('t1');
    await source.unregister();
    await source.unregister();
    expect(source.tokenOf('a'), isNull);
  });

  test('without a session both calls are 401', () async {
    session.staff = null;
    await expectLater(source.register('t'), throwsA(isA<DioException>()));
    await expectLater(source.unregister(), throwsA(isA<DioException>()));
  });
}
