import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:admin_auth/src/features/sign_in/data/datasources/sign_in_remote_data_source.dart';
import 'package:admin_auth/src/features/sign_in/domain/repositories/sign_in_repository.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:mocktail/mocktail.dart';

import '../../../helpers/staff_fixtures.dart';

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

class _MockSignInRemoteDataSource extends Mock
    implements SignInRemoteDataSource {}

void main() {
  late GetIt getIt;

  setUpAll(() {
    registerFallbackValue(
      const api.AuthStaffSignInRequest(email: '', password: ''),
    );
  });

  setUp(() async {
    getIt = GetIt.asNewInstance()
      ..registerSingleton<ApiRequestHeadersProvider>(_MockHeadersProvider());
    final gh = GetItHelper(getIt);
    await api.AdminApiPackageModule().init(gh);
    await AdminAuthPackageModule().init(gh);
  });

  tearDown(() => getIt.reset());

  test('sign-in and the session share one store and token store', () async {
    final dataSource = _MockSignInRemoteDataSource();
    when(
      () => dataSource.signIn(any()),
    ).thenAnswer((_) async => sessionResponse(accessToken: 'access-9'));
    getIt
      ..allowReassignment = true
      ..registerSingleton<SignInRemoteDataSource>(dataSource);

    final result = await getIt<SignInRepository>().signIn(
      email: 'admin@kezin.test',
      password: 'secret',
    );

    expect(result.isRight(), isTrue);
    expect(getIt<SessionRepository>().currentStaff(), admin);
    expect(getIt<api.StaffAccessTokenStore>().token, 'access-9');
  });
}
