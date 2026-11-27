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

void main() {
  late _MockSignInRepository repository;
  late SignInUseCase useCase;

  setUp(() {
    repository = _MockSignInRepository();
    useCase = SignInUseCase(repository);
  });

  void answer(Either<Failure, StaffMember> result) => when(
    () => repository.signIn(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result);

  test('trims the e-mail, keeps the password and returns the staff', () async {
    answer(const Right(admin));

    final result = await useCase(
      const SignInParams(email: '  admin@kezin.test ', password: ' pass '),
    );

    expect(result, const Right<Failure, StaffMember>(admin));
    verify(
      () => repository.signIn(email: 'admin@kezin.test', password: ' pass '),
    ).called(1);
  });

  test('passes the failure through', () async {
    const failure = StaffCredentialsInvalidFailure(source: 'test');
    answer(const Left(failure));

    final result = await useCase(
      const SignInParams(email: 'admin@kezin.test', password: 'x'),
    );

    expect(result, const Left<Failure, StaffMember>(failure));
  });
}
