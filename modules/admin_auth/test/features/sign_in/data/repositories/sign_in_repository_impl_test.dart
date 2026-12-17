import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/features/sign_in/data/datasources/sign_in_remote_data_source.dart';
import 'package:admin_auth/src/features/sign_in/data/repositories/sign_in_repository_impl.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/staff_fixtures.dart';

class _MockSignInRemoteDataSource extends Mock
    implements SignInRemoteDataSource {}

DioException _errorResponse(
  int statusCode,
  String errorCode, {
  String? blockedUntil,
}) {
  final request = RequestOptions(path: '/v1/admin/auth/sign-in');
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: statusCode,
      data: {
        'message': 'Server text',
        'code': statusCode,
        'details': {
          'type': 'banner',
          'status_code': statusCode,
          'error_code': errorCode,
          'blocked_until': ?blockedUntil,
        },
      },
    ),
  );
}

void main() {
  late _MockSignInRemoteDataSource dataSource;
  late api.StaffAccessTokenStore tokenStore;
  late StaffSessionStore sessionStore;
  late SignInRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const api.AuthStaffSignInRequest(email: '', password: ''),
    );
  });

  setUp(() {
    dataSource = _MockSignInRemoteDataSource();
    tokenStore = api.StaffAccessTokenStore();
    sessionStore = StaffSessionStore(tokenStore);
    repository = SignInRepositoryImpl(dataSource, sessionStore);
  });

  Future<Failure> failureFor(Object error) async {
    when(() => dataSource.signIn(any())).thenThrow(error);
    final result = await repository.signIn(
      email: 'admin@example.test',
      password: 'secret',
    );
    expect(sessionStore.staff, isNull);
    expect(tokenStore.token, isNull);
    return result.fold((failure) => failure, (_) => fail('expected failure'));
  }

  test('success sends the credentials and opens the session', () async {
    when(
      () => dataSource.signIn(any()),
    ).thenAnswer((_) async => sessionResponse(isEmergency: true));

    final result = await repository.signIn(
      email: 'admin@example.test',
      password: 'secret',
    );

    final staff = result.getOrElse(() => fail('expected success'));
    expect(staff.email, 'admin@example.test');
    expect(staff.role, AdminStaffRole.admin);
    expect(staff.isEmergency, isTrue);
    expect(sessionStore.staff, staff);
    expect(tokenStore.token, 'access-1');
    final request =
        verify(() => dataSource.signIn(captureAny())).captured.single
            as api.AuthStaffSignInRequest;
    expect(request.email, 'admin@example.test');
    expect(request.password, 'secret');
  });

  test('maps every staff role', () async {
    const roles = {
      api.StaffRole.superAdmin: AdminStaffRole.superAdmin,
      api.StaffRole.admin: AdminStaffRole.admin,
      api.StaffRole.moderator: AdminStaffRole.moderator,
      api.StaffRole.support: AdminStaffRole.support,
    };
    for (final MapEntry(:key, :value) in roles.entries) {
      when(
        () => dataSource.signIn(any()),
      ).thenAnswer((_) async => sessionResponse(role: key));
      final result = await repository.signIn(email: 'a', password: 'b');
      expect(result.getOrElse(() => fail('success')).role, value);
    }
  });

  test('STAFF_CREDENTIALS_INVALID is a credentials failure', () async {
    expect(
      await failureFor(_errorResponse(401, 'STAFF_CREDENTIALS_INVALID')),
      isA<StaffCredentialsInvalidFailure>(),
    );
  });

  test('STAFF_ACCOUNT_LOCKED carries blocked_until', () async {
    expect(
      await failureFor(
        _errorResponse(
          403,
          'STAFF_ACCOUNT_LOCKED',
          blockedUntil: '2026-11-27T10:15:00Z',
        ),
      ),
      isA<StaffAccountLockedFailure>().having(
        (f) => f.blockedUntil,
        'blockedUntil',
        DateTime.utc(2026, 11, 27, 10, 15),
      ),
    );
  });

  test('STAFF_ACCOUNT_LOCKED without blocked_until', () async {
    expect(
      await failureFor(_errorResponse(403, 'STAFF_ACCOUNT_LOCKED')),
      isA<StaffAccountLockedFailure>().having(
        (f) => f.blockedUntil,
        'blockedUntil',
        isNull,
      ),
    );
  });

  test('disabled, suspended and rate-limited have their own failure', () async {
    expect(
      await failureFor(_errorResponse(403, 'STAFF_ACCOUNT_DISABLED')),
      isA<StaffAccountDisabledFailure>(),
    );
    expect(
      await failureFor(_errorResponse(403, 'ACCOUNT_SUSPENDED')),
      isA<StaffAccountSuspendedFailure>(),
    );
    expect(
      await failureFor(_errorResponse(429, 'RATE_LIMITED')),
      isA<StaffSignInRateLimitedFailure>(),
    );
  });

  test('an unknown code stays an admin API failure', () async {
    expect(
      await failureFor(_errorResponse(400, 'SOMETHING_NEW')),
      isA<api.AdminApiFailure>().having(
        (f) => f.errorCode,
        'errorCode',
        'SOMETHING_NEW',
      ),
    );
  });

  test('a transport failure stays as it is', () async {
    expect(
      await failureFor(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ),
      ),
      isA<NoConnectionFailure>(),
    );
  });

  test('an undecodable success body is an invalid response', () async {
    expect(
      await failureFor(ArgumentError('Unexpected JSON property.')),
      isA<InvalidResponseFailure>(),
    );
  });
}
