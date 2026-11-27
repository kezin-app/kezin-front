import 'package:admin_auth/src/features/session/data/datasources/session_remote_data_source.dart';
import 'package:admin_auth/src/features/session/data/repositories/session_repository_impl.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late _MockSessionRemoteDataSource remote;
  late _MockTokenStorage tokenStorage;
  late SessionRepositoryImpl repository;

  setUp(() {
    remote = _MockSessionRemoteDataSource();
    tokenStorage = _MockTokenStorage();
    when(() => tokenStorage.clearTokens()).thenAnswer((_) async {});
    repository = SessionRepositoryImpl(remote, tokenStorage);
  });

  group('signOut', () {
    test('clears the tokens after a successful server call', () async {
      when(() => remote.signOut()).thenAnswer((_) async {});

      final result = await repository.signOut();

      expect(result.isRight(), isTrue);
      verify(() => tokenStorage.clearTokens()).called(1);
    });

    test('clears the tokens when the server call fails', () async {
      when(() => remote.signOut()).thenThrow(Exception('offline'));

      final result = await repository.signOut();

      expect(result.isLeft(), isTrue);
      verify(() => tokenStorage.clearTokens()).called(1);
    });
  });

  test('a cancelled current-user request maps to requestCancelled', () async {
    when(
      () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenThrow(const ApiException(type: ApiExceptionType.cancel));

    final result = await repository.getCurrentUser();

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<RequestCancelledFailure>(),
    );
  });
}

class _MockSessionRemoteDataSource extends Mock
    implements SessionRemoteDataSource {}

class _MockTokenStorage extends Mock implements TokenStorage {}
