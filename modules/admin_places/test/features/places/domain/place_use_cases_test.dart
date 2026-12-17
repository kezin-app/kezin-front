import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/domain/repositories/place_repository.dart';
import 'package:admin_places/src/features/places/domain/usecases/change_place_state_use_case.dart';
import 'package:admin_places/src/features/places/domain/usecases/list_places_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/place_fixtures.dart';

class _MockPlaces extends Mock implements PlaceRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

PlaceStateChange _change({
  PlaceState target = PlaceState.archived,
  String reason = '  Closed for repairs.  ',
}) => PlaceStateChange(placeId: 'place-1', target: target, reason: reason);

String _verb(AdminStaffRole role) =>
    role == AdminStaffRole.support ? 'only reads' : 'may manage';

void main() {
  late _MockPlaces places;
  late _MockSession session;

  setUpAll(() {
    registerFallbackValue(const PlaceListQuery());
    registerFallbackValue(_change());
  });

  setUp(() {
    places = _MockPlaces();
    session = _MockSession();
    when(() => session.currentStaff)
        .thenReturn(_staff(AdminStaffRole.moderator));
  });

  group('ListPlacesUseCase', () {
    setUp(() {
      when(() => places.list(any())).thenAnswer(
        (_) async => Right(placePage([place()], canManage: false)),
      );
    });

    for (final role in AdminStaffRole.values) {
      test(
        '${role.name} ${_verb(role)}',
        () async {
          when(() => session.currentStaff).thenReturn(_staff(role));
          final result = await ListPlacesUseCase(places, session)(
            const PlaceListQuery(),
          );
          expect(
            result.getOrElse(() => throw StateError('failed')).canManage,
            role != AdminStaffRole.support,
          );
        },
      );
    }

    test('asks for page 1 at least and passes the query on', () async {
      await ListPlacesUseCase(places, session)(
        const PlaceListQuery(
          page: 0,
          sortKey: PlaceSortKey.checkedAt,
          ascending: false,
          state: PlaceState.archived,
          notChecked90DaysOnly: true,
        ),
      );
      final query =
          verify(() => places.list(captureAny())).captured.single
              as PlaceListQuery;
      expect(query.page, 1);
      expect(query.sortKey, PlaceSortKey.checkedAt);
      expect(query.ascending, isFalse);
      expect(query.state, PlaceState.archived);
      expect(query.notChecked90DaysOnly, isTrue);
    });

    test('a failure comes back as it is', () async {
      when(() => places.list(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 't',
            statusCode: 403,
            errorCode: 'FORBIDDEN',
            details: FailureDetails(statusCode: 403),
          ),
        ),
      );
      final result = await ListPlacesUseCase(places, session)(
        const PlaceListQuery(),
      );
      expect(_code(result), 'FORBIDDEN');
    });
  });

  group('ChangePlaceStateUseCase', () {
    setUp(() {
      when(() => places.changeState(any()))
          .thenAnswer((_) async => const Right(unit));
    });

    test('sends the trimmed reason', () async {
      final result = await ChangePlaceStateUseCase(places, session)(_change());
      expect(result.isRight(), isTrue);
      final sent =
          verify(() => places.changeState(captureAny())).captured.single
              as PlaceStateChange;
      expect(sent.reason, 'Closed for repairs.');
      expect(sent.target, PlaceState.archived);
    });

    test('Support is forbidden without a request', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      final result = await ChangePlaceStateUseCase(places, session)(_change());
      expect(_code(result), 'FORBIDDEN');
      verifyNever(() => places.changeState(any()));
    });

    test('nobody signed in is unauthorized without a request', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await ChangePlaceStateUseCase(places, session)(_change());
      expect(result.isLeft(), isTrue);
      verifyNever(() => places.changeState(any()));
    });

    for (final reason in ['', '    ', 'abcd', 'a' * 1001]) {
      test(
        'a reason of ${reason.trim().length} characters is refused',
        () async {
          final result = await ChangePlaceStateUseCase(places, session)(
            _change(reason: reason),
          );
          expect(_code(result), 'VALIDATION_ERROR');
          verifyNever(() => places.changeState(any()));
        },
      );
    }
  });
}
