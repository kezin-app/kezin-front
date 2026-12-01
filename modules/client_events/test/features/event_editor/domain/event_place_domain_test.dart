import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_place_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/search_event_addresses_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/place_fixtures.dart';

class _MockPlaces extends Mock implements EventPlaceRepository {}

void main() {
  late _MockPlaces places;

  setUp(() => places = _MockPlaces());

  group('ListEventPlacesUseCase (BRQ-04 S7.1)', () {
    void answer() => when(
      () => places.listPlaces(
        query: any(named: 'query'),
        categoryId: any(named: 'categoryId'),
        startAt: any(named: 'startAt'),
        endAt: any(named: 'endAt'),
      ),
    ).thenAnswer((_) async => Right([nature(), venue()]));

    test('a query of 2 characters is sent trimmed', () async {
      answer();
      final start = DateTime.utc(2026, 12, 5, 8);

      final result = await ListEventPlacesUseCase(places)(
        ListEventPlacesParams(
          query: ' ko ',
          categoryId: 'c-1',
          startAt: start,
        ),
      );

      expect(result.getOrElse(() => []), [nature(), venue()]);
      verify(
        () => places.listPlaces(
          query: 'ko',
          categoryId: 'c-1',
          startAt: start,
        ),
      ).called(1);
    });

    test('a query of 1 character lists all places', () async {
      answer();

      await ListEventPlacesUseCase(places)(
        const ListEventPlacesParams(query: 'k'),
      );

      verify(
        () => places.listPlaces(),
      ).called(1);
    });
  });

  group('SearchEventAddressesUseCase (BRQ-04 S7.5)', () {
    test('a short query sends no request', () async {
      final result = await SearchEventAddressesUseCase(places)('ab');

      expect(result, const Right<dynamic, List<AddressSuggestion>>([]));
      verifyNever(() => places.searchAddresses(any()));
    });

    test('a query of 3 characters is searched', () async {
      const found = AddressSuggestion(
        label: 'Abay 10',
        text: 'Abay 10, Almaty',
        latitude: 43.2,
        longitude: 76.9,
      );
      when(
        () => places.searchAddresses('abay'),
      ).thenAnswer((_) async => const Right([found]));

      final result = await SearchEventAddressesUseCase(places)(' abay ');

      expect(result.getOrElse(() => []), [found]);
    });
  });
}
