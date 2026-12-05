import 'package:client_plans/src/features/my_events/domain/entities/saved_event.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/load_saved_events_use_case.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/set_event_saved_params.dart';
import 'package:client_plans/src/features/my_events/domain/usecases/set_event_saved_use_case.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoad extends Mock implements LoadSavedEventsUseCase {}

class _MockSetSaved extends Mock implements SetEventSavedUseCase {}

SavedEvent _event(String id) => SavedEvent(
  eventId: id,
  title: 'Event $id',
  state: 'published',
  startAt: DateTime.utc(2026, 12, 10),
  endAt: DateTime.utc(2026, 12, 10, 3),
  location: 'Almaty',
  seatsLeft: 3,
  isFull: false,
);

void main() {
  late _MockLoad load;
  late _MockSetSaved setSaved;
  final a = _event('a');
  final b = _event('b');
  final c = _event('c');

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SetEventSavedParams('x', saved: false));
  });

  setUp(() {
    load = _MockLoad();
    setSaved = _MockSetSaved();
    when(() => load(any())).thenAnswer((_) async => Right([a, b, c]));
  });

  Future<SavedEventsBloc> loadedBloc() async {
    final bloc = SavedEventsBloc(load, setSaved)
      ..add(const SavedEventsEvent.loaded());
    await bloc.stream.firstWhere((state) => !state.loading);
    return bloc;
  }

  test('undo puts the unsaved event back at its place and saves it', () async {
    when(() => setSaved(any())).thenAnswer((_) async => const Right(unit));
    final bloc = await loadedBloc();

    bloc.add(SavedEventsEvent.unsaved(b));
    await bloc.stream.firstWhere((state) => state.removed == b);
    expect(bloc.state.items, [a, c]);

    bloc.add(const SavedEventsEvent.undone());
    await bloc.stream.firstWhere((state) => state.items.length == 3);
    expect(bloc.state.items, [a, b, c]);
    await pumpEventQueue();
    verify(() => setSaved(const SetEventSavedParams('b', saved: false)));
    verify(() => setSaved(const SetEventSavedParams('b', saved: true)));
    await bloc.close();
  });

  test('a failed unsave puts the event back and reports it', () async {
    when(
      () => setSaved(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 'test')));
    final bloc = await loadedBloc();

    bloc.add(SavedEventsEvent.unsaved(a));
    await bloc.stream.firstWhere((state) => state.actionFailureSerial == 1);
    expect(bloc.state.items, [a, b, c]);
    expect(bloc.state.removed, isNull);
    await bloc.close();
  });
}
