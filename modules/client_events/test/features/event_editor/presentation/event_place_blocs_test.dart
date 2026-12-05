import 'dart:async';

import 'package:client_events/src/features/event_editor/domain/entities/address_suggestion.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/get_event_place_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_event_places_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/search_event_addresses_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/address_search/address_search_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_detail/place_detail_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_list/place_list_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/place_fixtures.dart';

class _MockList extends Mock implements ListEventPlacesUseCase {}

class _MockSearch extends Mock implements SearchEventAddressesUseCase {}

class _MockGet extends Mock implements GetEventPlaceUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ListEventPlacesParams());
    registerFallbackValue(const GetEventPlaceParams('x'));
  });

  Future<void> wait(Duration duration) =>
      Future<void>.delayed(duration + const Duration(milliseconds: 50));

  group('PlaceListBloc', () {
    late _MockList list;

    setUp(() => list = _MockList());

    PlaceListBloc build() {
      final bloc = PlaceListBloc(
        ListEventPlacesParams(
          categoryId: 'c-1',
          startAt: DateTime.utc(2026, 12, 5, 8),
        ),
        list,
      );
      addTearDown(bloc.close);
      return bloc;
    }

    test('loads all places with the event time', () async {
      when(() => list(any())).thenAnswer((_) async => Right([nature()]));
      final bloc = build()..add(const PlaceListEvent.started());
      await wait(Duration.zero);

      expect(bloc.state.places, [nature()]);
      expect(bloc.state.status, const StateStatus.success());
      expect(
        verify(() => list(captureAny())).captured.single,
        ListEventPlacesParams(startAt: DateTime.utc(2026, 12, 5, 8)),
      );
    });

    test('a typed query waits for a pause and only the last is sent', () async {
      when(() => list(any())).thenAnswer((_) async => Right([venue()]));
      final bloc = build()
        ..add(const PlaceListEvent.queryChanged('t'))
        ..add(const PlaceListEvent.queryChanged('te'));
      await wait(PlaceListBloc.debounce);

      verify(() => list(any())).called(1);
      expect(bloc.state.query, 'te');
      expect(bloc.state.places, [venue()]);
    });

    test(
      'the category filter narrows the list to the event category',
      () async {
        when(() => list(any())).thenAnswer((_) async => Right([nature()]));
        build().add(const PlaceListEvent.categoryFilterToggled());
        await wait(Duration.zero);

        expect(
          verify(() => list(captureAny())).captured.single,
          ListEventPlacesParams(
            categoryId: 'c-1',
            startAt: DateTime.utc(2026, 12, 5, 8),
          ),
        );
      },
    );

    test('a failure is an error state that Retry reloads', () async {
      when(() => list(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      final bloc = build()..add(const PlaceListEvent.started());
      await wait(Duration.zero);
      expect(bloc.state.status.isError, isTrue);

      when(() => list(any())).thenAnswer((_) async => Right([nature()]));
      bloc.add(const PlaceListEvent.started());
      await wait(Duration.zero);

      expect(bloc.state.status.isSuccess, isTrue);
    });
  });

  group('AddressSearchBloc', () {
    late _MockSearch search;

    setUp(() => search = _MockSearch());

    const found = AddressSuggestion(
      label: 'Abay 10',
      text: 'Abay 10, Almaty',
      latitude: 43.2,
      longitude: 76.9,
    );

    test('a short query sends nothing', () async {
      final bloc = AddressSearchBloc(search);
      addTearDown(bloc.close);

      bloc.add(const AddressSearchEvent.queryChanged('ab'));
      await wait(AddressSearchBloc.debounce);

      verifyNever(() => search(any()));
      expect(bloc.state.results, isEmpty);
    });

    test('a query lists the addresses', () async {
      when(() => search('abay')).thenAnswer((_) async => const Right([found]));
      final bloc = AddressSearchBloc(search);
      addTearDown(bloc.close);

      bloc.add(const AddressSearchEvent.queryChanged('abay'));
      await wait(AddressSearchBloc.debounce);

      expect(bloc.state.results, [found]);
      expect(bloc.state.unavailable, isFalse);
    });

    test(
      'a failing search is unavailable, so the typed address is offered',
      () async {
        when(() => search(any())).thenAnswer(
          (_) async => const Left(UnknownFailure(source: 'test')),
        );
        final bloc = AddressSearchBloc(search);
        addTearDown(bloc.close);

        bloc.add(const AddressSearchEvent.queryChanged('abay'));
        await wait(AddressSearchBloc.debounce);

        expect(bloc.state.unavailable, isTrue);
        expect(bloc.state.query, 'abay');
      },
    );
  });

  group('PlaceHoursBloc (BRQ-04 A19)', () {
    late _MockGet get;

    setUp(() => get = _MockGet());

    PlaceHoursBloc build() {
      final bloc = PlaceHoursBloc(get);
      addTearDown(bloc.close);
      return bloc;
    }

    final start = DateTime.utc(2026, 12, 5, 8);
    final end = DateTime.utc(2026, 12, 5, 11);

    test('a closed place is a warning', () async {
      when(() => get(any())).thenAnswer(
        (_) async => Right(
          PlaceDetails(summary: nature(availability: 'closed')),
        ),
      );
      final bloc = build()
        ..add(
          PlaceHoursEvent.checked(placeId: 'n-1', startAt: start, endAt: end),
        );
      await wait(Duration.zero);

      expect(bloc.state.closedPlace, nature(availability: 'closed'));
      expect(
        verify(() => get(captureAny())).captured.single,
        GetEventPlaceParams('n-1', startAt: start, endAt: end),
      );
    });

    test('an open place or an unknown answer shows nothing', () async {
      when(() => get(any())).thenAnswer(
        (_) async => Right(PlaceDetails(summary: nature(availability: 'open'))),
      );
      final bloc = build()
        ..add(
          PlaceHoursEvent.checked(placeId: 'n-1', startAt: start, endAt: end),
        );
      await wait(Duration.zero);

      expect(bloc.state.closedPlace, isNull);
    });

    test('without a place or a time nothing is asked', () async {
      final bloc = build()
        ..add(const PlaceHoursEvent.checked())
        ..add(PlaceHoursEvent.checked(placeId: 'n-1', startAt: start));
      await wait(Duration.zero);

      verifyNever(() => get(any()));
      expect(bloc.state.closedPlace, isNull);
    });

    test('a failed check shows nothing', () async {
      when(() => get(any())).thenAnswer(
        (_) async => const Left(UnknownFailure(source: 'test')),
      );
      final bloc = build()
        ..add(
          PlaceHoursEvent.checked(placeId: 'n-1', startAt: start, endAt: end),
        );
      await wait(Duration.zero);

      expect(bloc.state.closedPlace, isNull);
    });
  });

  group('PlaceDetailBloc', () {
    late _MockGet get;

    setUp(() => get = _MockGet());

    PlaceDetailBloc build() {
      final bloc = PlaceDetailBloc(const GetEventPlaceParams('n-1'), get);
      addTearDown(bloc.close);
      return bloc;
    }

    test('the first load shows the loader', () async {
      final answer = Completer<Either<Failure, PlaceDetails>>();
      when(() => get(any())).thenAnswer((_) => answer.future);
      final bloc = build()..add(const PlaceDetailEvent.started());
      await wait(Duration.zero);

      expect(bloc.state.status.isLoading, isTrue);
      expect(bloc.state.retrying, isFalse);
      answer.complete(Right(details()));
    });

    test(
      'Retry keeps the error with Retry loading until the answer',
      () async {
        when(() => get(any())).thenAnswer(
          (_) async => const Left(UnknownFailure(source: 'test')),
        );
        final bloc = build()..add(const PlaceDetailEvent.started());
        await wait(Duration.zero);
        expect(bloc.state.status.isError, isTrue);

        final answer = Completer<Either<Failure, PlaceDetails>>();
        when(() => get(any())).thenAnswer((_) => answer.future);
        bloc.add(const PlaceDetailEvent.started());
        await wait(Duration.zero);

        expect(bloc.state.status.isError, isTrue);
        expect(bloc.state.retrying, isTrue);

        answer.complete(Right(details()));
        await wait(Duration.zero);

        expect(bloc.state.status.isSuccess, isTrue);
        expect(bloc.state.retrying, isFalse);
        expect(bloc.state.place, details());
      },
    );
  });
}
