import 'package:client_feed/src/common/session/data/repositories/session_status_repository_impl.dart';
import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:client_feed/src/common/session/domain/usecases/read_guest_city_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockSession extends Mock implements SessionStatusRepository {}

class _MockChoices extends Mock implements GuestChoicesStore {}

void main() {
  group('SessionStatusRepositoryImpl', () {
    late _MockTokenStorage tokens;
    late SessionStatusRepositoryImpl repository;

    setUp(() {
      tokens = _MockTokenStorage();
      repository = SessionStatusRepositoryImpl(tokens);
    });

    test('a stored refresh token is a signed-in user', () async {
      when(() => tokens.containsRefreshToken()).thenAnswer((_) async => true);

      expect(await repository.isSignedIn(), const Right<Failure, bool>(true));
    });

    test('a storage error is a failure', () async {
      when(() => tokens.containsRefreshToken()).thenThrow(StateError('boom'));

      expect((await repository.isSignedIn()).isLeft(), isTrue);
    });
  });

  group('ReadGuestCityUseCase', () {
    late _MockSession session;
    late _MockChoices choices;
    late ReadGuestCityUseCase useCase;

    setUp(() {
      session = _MockSession();
      choices = _MockChoices();
      useCase = ReadGuestCityUseCase(session, choices);
    });

    test('a signed-in user has no guest city', () async {
      when(
        () => session.isSignedIn(),
      ).thenAnswer((_) async => const Right(true));

      expect(
        await useCase(const NoParams()),
        const Right<Failure, String?>(null),
      );
      verifyNever(() => choices.read());
    });

    test('a guest gets the city kept on the device', () async {
      when(
        () => session.isSignedIn(),
      ).thenAnswer((_) async => const Right(false));
      when(() => choices.read()).thenAnswer(
        (_) async => const Right(GuestChoices(cityId: 'city-1')),
      );

      expect(
        await useCase(const NoParams()),
        const Right<Failure, String?>('city-1'),
      );
    });

    test('an unreadable session or store is a failure', () async {
      const failure = UnknownFailure(source: 'test');
      when(
        () => session.isSignedIn(),
      ).thenAnswer((_) async => const Left(failure));

      expect(
        await useCase(const NoParams()),
        const Left<Failure, String?>(failure),
      );

      when(
        () => session.isSignedIn(),
      ).thenAnswer((_) async => const Right(false));
      when(() => choices.read()).thenAnswer((_) async => const Left(failure));

      expect(
        await useCase(const NoParams()),
        const Left<Failure, String?>(failure),
      );
    });
  });
}
