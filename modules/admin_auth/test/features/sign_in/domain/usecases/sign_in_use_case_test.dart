import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:admin_auth/src/features/sign_in/domain/repositories/sign_in_repository.dart';
import 'package:admin_auth/src/features/sign_in/domain/usecases/sign_in_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/staff_fixtures.dart';

class _MockSignInRepository extends Mock implements SignInRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockSignInRepository repository;
  late SignInUseCase useCase;

  late _MockAnalyticsProvider analytics;

  setUpAll(() => registerFallbackValue(const AnalyticsEvent(name: 'x')));

  setUp(() {
    repository = _MockSignInRepository();
    useCase = SignInUseCase(repository);
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
  });

  tearDown(() => Analytics.initialize([]));

  Future<Map<String, dynamic>?> trackedProperties() async {
    await pumpEventQueue();
    final event =
        verify(() => analytics.track(captureAny())).captured.single
            as AnalyticsEvent;
    return event.properties;
  }

  void answer(Either<Failure, StaffMember> result) => when(
    () => repository.signIn(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  test('trims the e-mail, keeps the password and returns the staff', () async {
    answer(const Right(admin));

    final result = await useCase(
      const SignInParams(email: '  admin@example.test ', password: ' pass '),
    );

    expect(result, const Right<Failure, StaffMember>(admin));
    verify(
      () => repository.signIn(email: 'admin@example.test', password: ' pass '),
    ).called(1);
  });

  test('passes the failure through', () async {
    const failure = StaffCredentialsInvalidFailure(source: 'test');
    answer(const Left(failure));

    final result = await useCase(
      const SignInParams(email: 'admin@example.test', password: 'x'),
    );

    expect(result, const Left<Failure, StaffMember>(failure));
  });

  test('failure analytics carry a mapped error code', () async {
    answer(const Left(StaffCredentialsInvalidFailure(source: 'test')));

    await useCase(const SignInParams(email: 'a@example.test', password: 'x'));

    final properties = await trackedProperties();
    expect(
      properties?[AnalyticsPropertyKeys.errorCode],
      'STAFF_CREDENTIALS_INVALID',
    );
  });

  test('failure analytics carry an unmapped admin API error code', () async {
    answer(
      const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 400,
          errorCode: 'SOMETHING_NEW',
        ),
      ),
    );

    await useCase(
      const SignInParams(email: 'a@example.test', password: 'secret'),
    );

    final properties = await trackedProperties();
    expect(properties?[AnalyticsPropertyKeys.errorCode], 'SOMETHING_NEW');
    expect(properties?.values, isNot(contains('secret')));
    expect(properties?.values, isNot(contains('a@example.test')));
  });
}
