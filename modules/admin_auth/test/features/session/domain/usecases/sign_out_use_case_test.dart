import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:admin_auth/src/features/session/domain/usecases/sign_out_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSessionRepository extends Mock implements SessionRepository {}

void main() {
  test('clears the session', () async {
    final repository = _MockSessionRepository();
    when(repository.signOut).thenAnswer((_) async {});

    final result = await SignOutUseCase(repository)(const NoParams());

    expect(result.isRight(), isTrue);
    verify(repository.signOut).called(1);
  });
}
