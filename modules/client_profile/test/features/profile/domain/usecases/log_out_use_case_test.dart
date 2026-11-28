import 'package:client_profile/src/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:client_profile/src/features/profile/domain/usecases/log_out_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late _MockUserProfileRepository repository;
  late LogOutUseCase useCase;

  setUp(() {
    repository = _MockUserProfileRepository();
    useCase = LogOutUseCase(repository);
  });

  test('signs out through the repository', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    final result = await useCase(const NoParams());

    expect(result.isRight(), isTrue);
    verify(repository.logOut).called(1);
  });

  test('a remote failure still ends signed out (FR-010)', () async {
    when(repository.logOut).thenAnswer(
      (_) async => const Left<Failure, void>(UnknownFailure(source: 'test')),
    );

    final result = await useCase(const NoParams());

    expect(result.isRight(), isTrue);
  });
}

class _MockUserProfileRepository extends Mock
    implements UserProfileRepository {}
