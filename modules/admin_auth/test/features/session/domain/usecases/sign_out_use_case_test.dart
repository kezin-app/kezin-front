import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:admin_auth/src/features/session/domain/usecases/sign_out_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late _MockSessionRepository repository;

  setUp(() => repository = _MockSessionRepository());

  test('returns the repository result', () async {
    when(
      () => repository.signOut(),
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    final result = await SignOutUseCase(repository)(const NoParams());

    expect(result.isRight(), isTrue);
    verify(() => repository.signOut()).called(1);
  });

  test('passes a failure through', () async {
    const failure = UnknownFailure(source: 'auth/logout');
    when(
      () => repository.signOut(),
    ).thenAnswer((_) async => const Left<Failure, void>(failure));

    final result = await SignOutUseCase(repository)(const NoParams());

    expect(result, const Left<Failure, void>(failure));
  });
}

class _MockSessionRepository extends Mock implements SessionRepository {}
