import 'dart:async';

import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/usecases/check_registration_age_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/registration_harness.dart';

class _MockLoad extends Mock implements LoadRegistrationDataUseCase {}

class _MockCheckAge extends Mock implements CheckRegistrationAgeUseCase {}

class _MockRegister extends Mock implements RegisterUserUseCase {}

void main() {
  setUpAll(() {
    RegistrationHarness.setUpAll();
    registerFallbackValue(DateTime(2000));
  });

  late _MockLoad load;
  late _MockCheckAge checkAge;
  late _MockRegister registerUser;
  late RegistrationBloc bloc;
  final dateOfBirth = DateTime(2000, 5, 17);

  setUp(() {
    load = _MockLoad();
    checkAge = _MockCheckAge();
    registerUser = _MockRegister();
    when(() => load(any())).thenAnswer(
      (_) async => Right(registrationData(categories: [volleyball])),
    );
    when(
      () => checkAge(any()),
    ).thenAnswer((invocation) async => Right(dateOfBirth));
    when(
      () => registerUser(any()),
    ).thenAnswer((_) async => const Right('user-1'));
    bloc = RegistrationBloc(load, checkAge, registerUser);
    addTearDown(bloc.close);
  });

  Future<void> started() async {
    bloc.add(const RegistrationEvent.started(languageCode: 'ru'));
    await pumpEventQueue();
  }

  test('starts with both consents unticked (R9)', () {
    expect(bloc.state.c1Granted, isFalse);
    expect(bloc.state.c5Granted, isFalse);
  });

  test('loads in the language and preselects the default city', () async {
    await started();

    verify(() => load('ru')).called(1);
    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.cityId, almaty.id);
  });

  test('a failed load can be retried', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(() => load(any())).thenAnswer((_) async => const Left(failure));
    await started();
    expect(bloc.state.loadStatus, const StateStatus.error(failure));

    when(
      () => load(any()),
    ).thenAnswer((_) async => Right(registrationData()));
    await started();

    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.data, registrationData());
  });

  test('the date step checks the age once per submit', () async {
    bloc.add(RegistrationEvent.dateOfBirthChanged(dateOfBirth));
    await pumpEventQueue();
    bloc.add(const RegistrationEvent.dateOfBirthSubmitted());
    await pumpEventQueue();

    verify(() => checkAge(dateOfBirth)).called(1);
    expect(bloc.state.ageStatus, const StateStatus.success());

    // A new date resets the check.
    bloc.add(RegistrationEvent.dateOfBirthChanged(DateTime(2001)));
    await pumpEventQueue();
    expect(bloc.state.ageStatus, const StateStatus.initial());
  });

  test('an under-age date is an age error', () async {
    const failure = UnderMinimumAgeFailure(minimumAge: 18, source: 'test');
    when(() => checkAge(any())).thenAnswer((_) async => const Left(failure));
    bloc.add(RegistrationEvent.dateOfBirthChanged(dateOfBirth));
    await pumpEventQueue();
    bloc.add(const RegistrationEvent.dateOfBirthSubmitted());
    await pumpEventQueue();

    expect(bloc.state.ageStatus, const StateStatus.error(failure));
  });

  test('submits what was entered, once', () async {
    await started();
    final pending = Completer<Either<Failure, String>>();
    when(() => registerUser(any())).thenAnswer((_) => pending.future);
    bloc
      ..add(const RegistrationEvent.c1Changed(granted: true))
      ..add(const RegistrationEvent.c5Changed(granted: true))
      ..add(RegistrationEvent.dateOfBirthChanged(dateOfBirth))
      ..add(const RegistrationEvent.displayNameChanged(' Aigerim '))
      ..add(
        RegistrationEvent.interestToggled(id: volleyball.id, selected: true),
      )
      ..add(const RegistrationEvent.submitted())
      ..add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    pending.complete(const Right('user-1'));
    await pumpEventQueue();

    final params =
        verify(() => registerUser(captureAny())).captured.single
            as RegisterUserParams;
    expect(
      params,
      RegisterUserParams(
        c1Granted: true,
        c5Granted: true,
        documents: currentDocuments,
        dateOfBirth: dateOfBirth,
        displayName: ' Aigerim ',
        interestIds: [volleyball.id],
        cityId: almaty.id,
      ),
    );
    expect(bloc.state.submitStatus, const StateStatus.success());
  });

  test('editing the name clears its error only', () async {
    await started();
    bloc.add(RegistrationEvent.dateOfBirthChanged(dateOfBirth));
    const nameFailure = DisplayNameTooShortFailure(
      minLength: 2,
      source: 'test',
    );
    when(
      () => registerUser(any()),
    ).thenAnswer((_) async => const Left(nameFailure));
    bloc.add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.error(nameFailure));

    bloc.add(const RegistrationEvent.displayNameChanged('Ai'));
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.initial());

    const blocked = RegistrationBlockedFailure(retryAt: null, source: 'test');
    when(
      () => registerUser(any()),
    ).thenAnswer((_) async => const Left(blocked));
    bloc.add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    bloc.add(const RegistrationEvent.displayNameChanged('Aig'));
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.error(blocked));
  });

  test('an interest can be removed again', () async {
    bloc.add(
      RegistrationEvent.interestToggled(id: volleyball.id, selected: true),
    );
    await pumpEventQueue();
    bloc.add(
      RegistrationEvent.interestToggled(id: volleyball.id, selected: false),
    );
    await pumpEventQueue();

    expect(bloc.state.interestIds, isEmpty);
  });
}
