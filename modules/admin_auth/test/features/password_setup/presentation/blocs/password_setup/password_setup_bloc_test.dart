import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:admin_auth/src/features/password_setup/domain/usecases/set_up_password_use_case.dart';
import 'package:admin_auth/src/features/password_setup/presentation/blocs/password_setup/password_setup_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSetUpPasswordUseCase extends Mock implements SetUpPasswordUseCase {}

const _token = 'kezin-setup-demo-0000000000000000000001';
const _password = 'correct horse battery';

void main() {
  late _MockSetUpPasswordUseCase useCase;

  setUpAll(() {
    registerFallbackValue(
      const SetUpPasswordParams(token: '', password: '', confirmation: ''),
    );
  });

  setUp(() {
    useCase = _MockSetUpPasswordUseCase();
    when(() => useCase.isWellFormedToken(any())).thenAnswer(
      (invocation) => invocation.positionalArguments.single == _token,
    );
  });

  void answer(Either<Failure, Unit> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  Future<PasswordSetupBloc> filledBloc() async {
    final bloc = PasswordSetupBloc(useCase, _token)
      ..add(const PasswordSetupEvent.passwordChanged(_password))
      ..add(const PasswordSetupEvent.confirmationChanged(_password));
    addTearDown(bloc.close);
    await pumpEventQueue();
    return bloc;
  }

  Future<PasswordSetupState> submit(PasswordSetupBloc bloc) async {
    bloc.add(const PasswordSetupEvent.submitted());
    await pumpEventQueue();
    return bloc.state;
  }

  test('a missing or malformed token is an invalid link from the start', () {
    for (final token in [null, 'short']) {
      final bloc = PasswordSetupBloc(useCase, token);
      addTearDown(bloc.close);
      expect(bloc.state.linkInvalid, isTrue);
      expect(bloc.state.canSubmit, isFalse);
    }
    final bloc = PasswordSetupBloc(useCase, _token);
    addTearDown(bloc.close);
    expect(bloc.state.linkInvalid, isFalse);
  });

  test('submit needs both entries', () async {
    final bloc = PasswordSetupBloc(useCase, _token);
    addTearDown(bloc.close);
    bloc.add(const PasswordSetupEvent.passwordChanged(_password));
    await submit(bloc);

    verifyNever(() => useCase(any()));
    expect(bloc.state.canSubmit, isFalse);
  });

  test('success sends the entries and drops them', () async {
    answer(const Right(unit));
    final bloc = await filledBloc();

    final state = await submit(bloc);

    final params =
        verify(() => useCase(captureAny())).captured.single
            as SetUpPasswordParams;
    expect(params.token, _token);
    expect(params.password, _password);
    expect(params.confirmation, _password);
    expect(state.status.isSuccess, isTrue);
    expect(state.password, isEmpty);
    expect(state.confirmation, isEmpty);
  });

  test('a broken rule keeps the entries and shows the failure', () async {
    const failure = PasswordSetupValidationFailure(
      source: 'test',
      confirmationMismatch: true,
    );
    answer(const Left(failure));
    final bloc = await filledBloc();

    final state = await submit(bloc);

    expect(state.failure, failure);
    expect(state.status.isInitial, isTrue);
    expect(state.password, _password);

    bloc.add(const PasswordSetupEvent.confirmationChanged('x'));
    await pumpEventQueue();
    expect(bloc.state.failure, isNull);
  });

  test('a weak password drops the entries', () async {
    const failure = PasswordTooWeakFailure(source: 'test');
    answer(const Left(failure));
    final bloc = await filledBloc();

    final state = await submit(bloc);

    expect(state.failure, failure);
    expect(state.linkInvalid, isFalse);
    expect(state.password, isEmpty);
    expect(state.confirmation, isEmpty);
  });

  test('SETUP_TOKEN_INVALID turns the screen into the invalid link', () async {
    answer(const Left(SetupTokenInvalidFailure(source: 'test')));
    final bloc = await filledBloc();

    final state = await submit(bloc);

    expect(state.linkInvalid, isTrue);
    expect(state.password, isEmpty);
  });

  test('state and events never print the token or a password', () async {
    final bloc = await filledBloc();
    final text = [
      bloc.state,
      const PasswordSetupEvent.passwordChanged(_password),
      const PasswordSetupEvent.confirmationChanged(_password),
    ].join(' ');

    expect(text, isNot(contains(_password)));
    expect(text, isNot(contains(_token)));
  });
}
