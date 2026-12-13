import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/common/domain/services/place_catalog_changes.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/confirm_place_information_use_case.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/load_place_form_use_case.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/place_form_invalid_failure.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/save_place_use_case.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/search_place_locations_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/place_form_fixtures.dart';

class _MockRepository extends Mock implements PlaceFormRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@kezin.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

const _notFound = AdminApiFailure(
  source: 't',
  statusCode: 404,
  errorCode: 'PLACE_NOT_FOUND',
  details: FailureDetails(statusCode: 404),
);

void main() {
  late _MockRepository repository;
  late _MockSession session;

  setUpAll(() {
    registerFallbackValue(natureDraft());
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(() => repository.catalog())
        .thenAnswer((_) async => const Right(placeCatalog));
    when(() => repository.get(any()))
        .thenAnswer((_) async => Right(placeDetails()));
    when(() => repository.create(any()))
        .thenAnswer((_) async => Right(placeDetails()));
    when(() => repository.update(any(), any()))
        .thenAnswer((_) async => Right(placeDetails()));
  });

  group('LoadPlaceFormUseCase', () {
    test('a new place loads the choices only', () async {
      final result = await LoadPlaceFormUseCase(repository, session)(
        const LoadPlaceFormParams(),
      );
      final data = result.getOrElse(() => throw StateError('failed'));
      expect(data.place, isNull);
      expect(data.catalog, placeCatalog);
      expect(data.canEdit, isTrue);
      verifyNever(() => repository.get(any()));
    });

    test('an edited place loads with the choices', () async {
      final result = await LoadPlaceFormUseCase(repository, session)(
        const LoadPlaceFormParams(placeId: 'place-1'),
      );
      expect(
        result.getOrElse(() => throw StateError('failed')).place?.placeId,
        'place-1',
      );
    });

    test('Support may read but not edit', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      final result = await LoadPlaceFormUseCase(repository, session)(
        const LoadPlaceFormParams(placeId: 'place-1'),
      );
      expect(
        result.getOrElse(() => throw StateError('failed')).canEdit,
        isFalse,
      );
    });

    test('Support cannot open a new place and nothing is requested', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      final result = await LoadPlaceFormUseCase(repository, session)(
        const LoadPlaceFormParams(),
      );
      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.catalog());
      verifyNever(() => repository.get(any()));
    });

    test('a missing place comes back as its failure', () async {
      when(() => repository.get(any()))
          .thenAnswer((_) async => const Left(_notFound));
      final result = await LoadPlaceFormUseCase(repository, session)(
        const LoadPlaceFormParams(placeId: 'nope'),
      );
      expect(_code(result), 'PLACE_NOT_FOUND');
    });

    test('a failed catalog is a failure and the place is not read', () async {
      when(() => repository.catalog())
          .thenAnswer((_) async => const Left(_notFound));
      final result = await LoadPlaceFormUseCase(repository, session)(
        const LoadPlaceFormParams(placeId: 'place-1'),
      );
      expect(result.isLeft(), isTrue);
    });
  });

  group('SavePlaceUseCase', () {
    test('adds a new place and changes an existing one', () async {
      final useCase = SavePlaceUseCase(
        repository,
        session,
        PlaceCatalogChanges(),
      );
      expect(
        (await useCase(SavePlaceParams(draft: natureDraft()))).isRight(),
        isTrue,
      );
      expect(
        (await useCase(
          SavePlaceParams(placeId: 'place-1', draft: venueDraft()),
        )).isRight(),
        isTrue,
      );
      verify(() => repository.create(any())).called(1);
      verify(() => repository.update('place-1', any())).called(1);
    });

    test('refuses a broken form before any request, with its issues', () async {
      final result =
          await SavePlaceUseCase(repository, session, PlaceCatalogChanges())(
            SavePlaceParams(draft: natureDraft(nameRu: '')),
          );
      final failure = result.swap().getOrElse(() => throw StateError('ok'));
      expect(failure, isA<PlaceFormInvalidFailure>());
      expect((failure as PlaceFormInvalidFailure).issues, isNotEmpty);
      verifyNever(() => repository.create(any()));
    });

    test('Support is forbidden without a request', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      final result =
          await SavePlaceUseCase(repository, session, PlaceCatalogChanges())(
            SavePlaceParams(draft: natureDraft()),
          );
      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.create(any()));
    });

    test('nobody signed in is unauthorized without a request', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result =
          await SavePlaceUseCase(repository, session, PlaceCatalogChanges())(
            SavePlaceParams(draft: natureDraft()),
          );
      expect(result.isLeft(), isTrue);
      verifyNever(() => repository.create(any()));
    });

    test('a server refusal comes back with its code', () async {
      when(() => repository.update(any(), any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 't',
            statusCode: 409,
            errorCode: 'PLACE_ARCHIVED',
            details: FailureDetails(statusCode: 409),
          ),
        ),
      );
      final result =
          await SavePlaceUseCase(repository, session, PlaceCatalogChanges())(
            SavePlaceParams(placeId: 'place-1', draft: natureDraft()),
          );
      expect(_code(result), 'PLACE_ARCHIVED');
    });
  });

  group('ConfirmPlaceInformationUseCase', () {
    test(
      'saves the place as the server holds it with confirm_checked',
      () async {
        final result =
            await ConfirmPlaceInformationUseCase(
              repository,
              session,
              PlaceCatalogChanges(),
            )(
              'place-1',
            );
        expect(result.isRight(), isTrue);
        final sent =
            verify(() => repository.update('place-1', captureAny()))
                    .captured
                    .single
                as PlaceDraft;
        expect(sent.confirmChecked, isTrue);
        expect(sent.nameRu, 'Озеро');
      },
    );

    test('Support is forbidden without a request', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      final result =
          await ConfirmPlaceInformationUseCase(
            repository,
            session,
            PlaceCatalogChanges(),
          )(
            'place-1',
          );
      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => repository.get(any()));
    });

    test('a place that cannot be read is not changed', () async {
      when(() => repository.get(any()))
          .thenAnswer((_) async => const Left(_notFound));
      final result =
          await ConfirmPlaceInformationUseCase(
            repository,
            session,
            PlaceCatalogChanges(),
          )(
            'nope',
          );
      expect(_code(result), 'PLACE_NOT_FOUND');
      verifyNever(() => repository.update(any(), any()));
    });
  });

  group('PlaceCatalogChanges', () {
    test('a saved or confirmed place is announced', () async {
      final changes = PlaceCatalogChanges();
      var announced = 0;
      final subscription = changes.stream.listen((_) => announced++);
      addTearDown(subscription.cancel);

      await SavePlaceUseCase(repository, session, changes)(
        SavePlaceParams(draft: natureDraft()),
      );
      await ConfirmPlaceInformationUseCase(repository, session, changes)(
        'place-1',
      );
      await pumpEventQueue();

      expect(announced, 2);
    });

    test('a refused save is not', () async {
      final changes = PlaceCatalogChanges();
      var announced = 0;
      final subscription = changes.stream.listen((_) => announced++);
      addTearDown(subscription.cancel);
      when(
        () => repository.create(any()),
      ).thenAnswer((_) async => const Left(_notFound));

      await SavePlaceUseCase(repository, session, changes)(
        SavePlaceParams(draft: natureDraft()),
      );
      await pumpEventQueue();

      expect(announced, 0);
    });
  });

  group('SearchPlaceLocationsUseCase', () {
    test('a short query finds nothing and asks nothing', () async {
      final result = await SearchPlaceLocationsUseCase(repository)(' a ');
      expect(result.getOrElse(() => throw StateError('failed')), isEmpty);
      verifyNever(() => repository.searchLocations(any()));
    });

    test('searches with the trimmed query', () async {
      when(() => repository.searchLocations(any())).thenAnswer(
        (_) async => const Right([
          PlaceLocation(
            name: 'Kok-Tobe',
            address: 'Kok-Tobe hill',
            latitude: 43.23,
            longitude: 76.97,
          ),
        ]),
      );
      final result = await SearchPlaceLocationsUseCase(repository)(' kok ');
      expect(result.getOrElse(() => throw StateError('failed')), hasLength(1));
      verify(() => repository.searchLocations('kok')).called(1);
    });
  });
}
