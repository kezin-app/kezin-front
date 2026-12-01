import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/discard_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_draft_use_case.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_editor_fixtures.dart';

class _MockOpen extends Mock implements OpenEventEditorUseCase {}

class _MockUpdate extends Mock implements UpdateEventDraftUseCase {}

class _MockDiscard extends Mock implements DiscardEventDraftUseCase {}

void main() {
  late _MockOpen open;
  late _MockUpdate update;
  late _MockDiscard discard;

  setUpAll(() {
    registerFallbackValue(
      const OpenEventEditorParams(ownerId: 'x', languageCode: 'en'),
    );
    registerFallbackValue(
      const UpdateEventDraftParams(ownerId: 'x', draft: EventDraft()),
    );
  });

  setUp(() {
    open = _MockOpen();
    update = _MockUpdate();
    discard = _MockDiscard();
    when(() => update(any())).thenAnswer(
      (invocation) async => Right(
        (invocation.positionalArguments.first as UpdateEventDraftParams).draft,
      ),
    );
    when(() => discard(any())).thenAnswer((_) async => const Right(unit));
  });

  EventEditorBloc build() {
    final bloc = EventEditorBloc('u-1', open, update, discard);
    addTearDown(bloc.close);
    return bloc;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('without a kept Draft the form opens empty', () async {
    when(() => open(any())).thenAnswer(
      (_) async => const Right(EventEditorStart()),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'en'));
    await settle();

    expect(bloc.state.phase, EventEditorPhase.editing);
    expect(bloc.state.draft, const EventDraft());
    verify(
      () => open(
        const OpenEventEditorParams(ownerId: 'u-1', languageCode: 'en'),
      ),
    ).called(1);
  });

  test('a kept Draft offers the choice (AC22); Continue opens it', () async {
    when(() => open(any())).thenAnswer(
      (_) async => Right(EventEditorStart(draft: validDraft())),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'ru'));
    await settle();

    expect(bloc.state.phase, EventEditorPhase.choice);

    bloc.add(const EventEditorEvent.continued());
    await settle();

    expect(bloc.state.phase, EventEditorPhase.editing);
    expect(bloc.state.draft, validDraft());
  });

  test('New event discards the kept Draft and opens an empty form', () async {
    when(() => open(any())).thenAnswer(
      (_) async => Right(EventEditorStart(draft: validDraft())),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'en'));
    await settle();

    bloc.add(const EventEditorEvent.restarted());
    await settle();

    verify(() => discard('u-1')).called(1);
    expect(bloc.state.phase, EventEditorPhase.editing);
    expect(bloc.state.draft, const EventDraft());
  });

  test(
    'a change is shown, kept for the user and replaced by the normalized Draft',
    () async {
      when(() => open(any())).thenAnswer(
        (_) async => const Right(EventEditorStart()),
      );
      final normalized = validDraft().copyWith(title: 'Normalized title');
      when(() => update(any())).thenAnswer((_) async => Right(normalized));
      final bloc = build()
        ..add(const EventEditorEvent.started(languageCode: 'en'));
      await settle();
      final states = <EventDraft>[];
      bloc.stream.listen((state) => states.add(state.draft));

      bloc.add(EventEditorEvent.changed(validDraft()));
      await settle();

      expect(states, [validDraft(), normalized]);
      verify(
        () =>
            update(UpdateEventDraftParams(ownerId: 'u-1', draft: validDraft())),
      ).called(1);
    },
  );

  test('validation requested shows the empty required fields', () async {
    when(() => open(any())).thenAnswer(
      (_) async => const Right(EventEditorStart()),
    );
    final bloc = build()
      ..add(const EventEditorEvent.started(languageCode: 'en'));
    await settle();

    bloc.add(const EventEditorEvent.validationRequested());
    await settle();

    expect(bloc.state.showAllIssues, isTrue);
  });
}
