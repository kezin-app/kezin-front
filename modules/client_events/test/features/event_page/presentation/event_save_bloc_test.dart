import 'package:client_events/src/features/event_page/domain/usecases/set_event_saved_use_case.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_save/event_save_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSet extends Mock implements SetEventSavedUseCase {}

void main() {
  late _MockSet setSaved;
  late EventSaveBloc bloc;

  setUpAll(
    () => registerFallbackValue(const SetEventSavedParams('x', saved: true)),
  );

  setUp(() {
    setSaved = _MockSet();
    bloc = EventSaveBloc('e-1', setSaved);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('saving flips the icon and keeps what the server answers', () async {
    when(() => setSaved(any())).thenAnswer((_) async => const Right(true));

    bloc.add(const EventSaveEvent.toggled());
    await settle();

    expect(bloc.state.isSaved, isTrue);
    verify(
      () => setSaved(const SetEventSavedParams('e-1', saved: true)),
    ).called(1);
  });

  test('tapping a saved event removes it', () async {
    bloc.add(const EventSaveEvent.synced(isSaved: true));
    await settle();
    when(() => setSaved(any())).thenAnswer((_) async => const Right(false));

    bloc.add(const EventSaveEvent.toggled());
    await settle();

    expect(bloc.state.isSaved, isFalse);
    verify(
      () => setSaved(const SetEventSavedParams('e-1', saved: false)),
    ).called(1);
  });

  test('a failure reverts the icon and is reported once (Q-SAVE)', () async {
    when(
      () => setSaved(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

    bloc.add(const EventSaveEvent.toggled());
    await settle();

    expect(bloc.state.isSaved, isFalse);
    expect(bloc.state.busy, isFalse);
    expect(bloc.state.failureSerial, 1);
  });
}
