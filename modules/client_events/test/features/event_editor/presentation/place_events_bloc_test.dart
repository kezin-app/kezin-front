import 'dart:async';

import 'package:client_events/src/features/event_editor/domain/entities/place_event.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_events_page.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/list_place_events_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/set_place_event_saved_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_events/place_events_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockList extends Mock implements ListPlaceEventsUseCase {}

class _MockSetSaved extends Mock implements SetPlaceEventSavedUseCase {}

PlaceEvent _event(String id) =>
    PlaceEvent(eventId: id, title: id, startAt: DateTime.utc(2026, 12, 14));

void main() {
  late _MockList list;
  late _MockSetSaved setSaved;

  setUpAll(() {
    registerFallbackValue(const ListPlaceEventsParams('x'));
    registerFallbackValue(const SetPlaceEventSavedParams('x', saved: true));
  });

  setUp(() {
    list = _MockList();
    setSaved = _MockSetSaved();
  });

  PlaceEventsBloc build() {
    final bloc = PlaceEventsBloc('p-1', list, setSaved);
    addTearDown(bloc.close);
    return bloc;
  }

  void answerPage(int page, List<String> ids, {required bool hasNext}) =>
      when(
        () => list(ListPlaceEventsParams('p-1', page: page)),
      ).thenAnswer(
        (_) async => Right(
          PlaceEventsPage(
            events: ids.map(_event).toList(),
            page: page,
            hasNext: hasNext,
            total: 3,
          ),
        ),
      );

  List<String> ids(PlaceEventsBloc bloc) =>
      bloc.state.events.map((event) => event.eventId).toList();

  test('pages append without repeats and stop after the last one', () async {
    answerPage(1, ['a', 'b'], hasNext: true);
    answerPage(2, ['b', 'c'], hasNext: false);
    final bloc = build();

    for (var i = 0; i < 3; i++) {
      bloc.add(const PlaceEventsEvent.requested());
      await pumpEventQueue();
    }

    expect(ids(bloc), ['a', 'b', 'c']);
    expect(bloc.state.total, 3);
    verify(() => list(any())).called(2);
  });

  test('a failed page keeps the list and can be asked for again', () async {
    answerPage(1, ['a'], hasNext: true);
    when(
      () => list(const ListPlaceEventsParams('p-1', page: 2)),
    ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));
    final bloc = build()..add(const PlaceEventsEvent.requested());
    await pumpEventQueue();
    bloc.add(const PlaceEventsEvent.requested());
    await pumpEventQueue();
    expect(ids(bloc), ['a']);

    answerPage(2, ['b'], hasNext: false);
    bloc.add(const PlaceEventsEvent.requested());
    await pumpEventQueue();
    expect(ids(bloc), ['a', 'b']);
  });

  test('Save flips at once; a second tap meanwhile is dropped', () async {
    final answer = Completer<Either<Failure, bool>>();
    when(() => setSaved(any())).thenAnswer((_) => answer.future);
    final bloc = build()
      ..add(const PlaceEventsEvent.saveToggled('a', saved: true));
    await pumpEventQueue();
    expect(bloc.state.saved, {'a': true});

    bloc.add(const PlaceEventsEvent.saveToggled('a', saved: false));
    await pumpEventQueue();
    answer.complete(const Right(true));
    await pumpEventQueue();

    expect(bloc.state.saved, {'a': true});
    expect(bloc.state.savesInProgress, isEmpty);
    verify(() => setSaved(any())).called(1);
  });

  test('a failed Save goes back and is reported once', () async {
    when(
      () => setSaved(any()),
    ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));
    final bloc = build()
      ..add(const PlaceEventsEvent.saveToggled('a', saved: true));
    await pumpEventQueue();

    expect(bloc.state.saved, {'a': false});
    expect(bloc.state.failedToSave, isTrue);
    expect(bloc.state.saveFailureSerial, 1);
  });
}
