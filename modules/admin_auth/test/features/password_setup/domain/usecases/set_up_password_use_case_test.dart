import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:admin_auth/src/features/password_setup/domain/repositories/password_setup_repository.dart';
import 'package:admin_auth/src/features/password_setup/domain/usecases/set_up_password_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPasswordSetupRepository extends Mock
    implements PasswordSetupRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

const _token = 'kezin-setup-demo-0000000000000000000001';
const _password = 'correct horse battery';

void main() {
  late _MockPasswordSetupRepository repository;
  late SetUpPasswordUseCase useCase;
  late _MockAnalyticsProvider analytics;

  setUpAll(() => registerFallbackValue(const AnalyticsEvent(name: 'x')));

  setUp(() {
    repository = _MockPasswordSetupRepository();
    useCase = SetUpPasswordUseCase(repository);
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    when(
      () => repository.setUpPassword(
        token: any(named: 'token'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Right(unit));
  });

  tearDown(() => Analytics.initialize([]));

  Future<Either<Failure, Unit>> run({
    String token = _token,
    String password = _password,
    String? confirmation,
  }) => useCase(
    SetUpPasswordParams(
      token: token,
      password: password,
      confirmation: confirmation ?? password,
    ),
  );

  void verifyNothingSent() => verifyNever(
    () => repository.setUpPassword(
      token: any(named: 'token'),
      password: any(named: 'password'),
    ),
  );

  PasswordSetupValidationFailure validationFailure(
    Either<Failure, Unit> result,
  ) =>
      result.fold((failure) => failure, (_) => fail('expected failure'))
          as PasswordSetupValidationFailure;

  test('a valid password is sent with the token', () async {
    final result = await run();

    expect(result, const Right<Failure, Unit>(unit));
    verify(
      () => repository.setUpPassword(token: _token, password: _password),
    ).called(1);
  });

  test('12 characters is the shortest password sent', () async {
    expect((await run(password: 'a' * 11)).isLeft(), isTrue);
    expect((await run(password: 'a' * 12)).isRight(), isTrue);
  });

  test('fewer than 12 characters is too short and nothing is sent', () async {
    final failure = validationFailure(await run(password: 'short-pass1'));

    expect(failure.passwordError, PasswordRuleError.tooShort);
    expect(failure.confirmationMismatch, isFalse);
    verifyNothingSent();
  });

  test('characters are counted as code points, not UTF-16 units', () async {
    // Eleven emoji are 22 UTF-16 units but 11 characters.
    final failure = validationFailure(await run(password: '😀' * 11));

    expect(failure.passwordError, PasswordRuleError.tooShort);
  });

  test('more than 72 bytes is too long and nothing is sent', () async {
    expect((await run(password: 'a' * 72)).isRight(), isTrue);

    final failure = validationFailure(await run(password: 'a' * 73));
    expect(failure.passwordError, PasswordRuleError.tooLong);

    // 37 Cyrillic letters are 74 bytes in UTF-8.
    final cyrillic = validationFailure(await run(password: 'ж' * 37));
    expect(cyrillic.passwordError, PasswordRuleError.tooLong);
    verify(
      () => repository.setUpPassword(
        token: any(named: 'token'),
        password: any(named: 'password'),
      ),
    ).called(1);
  });

  test('different entries are a mismatch and nothing is sent', () async {
    final failure = validationFailure(
      await run(confirmation: '$_password!'),
    );

    expect(failure.passwordError, isNull);
    expect(failure.confirmationMismatch, isTrue);
    verifyNothingSent();
  });

  test('both rules are reported together', () async {
    final failure = validationFailure(
      await run(password: 'short', confirmation: 'other'),
    );

    expect(failure.passwordError, PasswordRuleError.tooShort);
    expect(failure.confirmationMismatch, isTrue);
  });

  test('a malformed token is an invalid link and nothing is sent', () async {
    for (final token in ['', 'x' * 31, 'x' * 129]) {
      final result = await run(token: token);
      expect(
        result.fold((failure) => failure, (_) => null),
        isA<SetupTokenInvalidFailure>(),
      );
    }
    verifyNothingSent();
    expect(useCase.isWellFormedToken(null), isFalse);
    expect(useCase.isWellFormedToken('x' * 32), isTrue);
    expect(useCase.isWellFormedToken('x' * 128), isTrue);
  });

  test(
    'analytics carry the error code but never the token or password',
    () async {
      when(
        () => repository.setUpPassword(
          token: any(named: 'token'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => const Left(PasswordTooWeakFailure(source: 'test')),
      );

      await run();
      await pumpEventQueue();

      final event =
          verify(() => analytics.track(captureAny())).captured.single
              as AnalyticsEvent;
      expect(event.name, 'staff_password_setup_usecase_failure');
      expect(
        event.properties?[AnalyticsPropertyKeys.errorCode],
        'PASSWORD_TOO_WEAK',
      );
      final text = '${event.name} ${event.properties}';
      expect(text, isNot(contains(_token)));
      expect(text, isNot(contains(_password)));
    },
  );

  test('a success is tracked without properties', () async {
    await run();
    await pumpEventQueue();

    final event =
        verify(() => analytics.track(captureAny())).captured.single
            as AnalyticsEvent;
    expect(event.name, 'staff_password_setup_usecase_success');
    expect(event.properties, isNull);
  });

  test('params never print the password', () {
    expect(
      const SetUpPasswordParams(
        token: _token,
        password: _password,
        confirmation: _password,
      ).toString(),
      isNot(contains(_password)),
    );
  });
}
