import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/usecases/restart_event_draft_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_editor_fixtures.dart';

class _MockDrafts extends Mock implements EventDraftRepository {}

void main() {
  late _MockDrafts drafts;
  late RestartEventDraftUseCase useCase;

  setUpAll(() => registerFallbackValue(const EventDraft()));

  setUp(() {
    drafts = _MockDrafts();
    useCase = RestartEventDraftUseCase(drafts);
    when(() => drafts.clear(any())).thenAnswer((_) async => const Right(unit));
  });

  test('clears the Draft and answers a fresh one (BRQ-04 AC22, R17)', () async {
    final result = (await useCase(
      RestartEventDraftParams(
        ownerId: 'u-1',
        languageCode: 'kk',
        now: testNow,
      ),
    )).getOrElse(() => throw StateError('failed'));

    verify(() => drafts.clear('u-1')).called(1);
    expect(result.draft.languages, {DraftLanguage.kk});
    expect(result.draft.visibility, isNull);
    expect(result.draft.isBlank, isTrue);
    expect(result.review.emptyRequired, 7);
    expect(result.review.issues, isNotEmpty);
  });

  test('keeps the place of "Create an event here" (BRQ-04 S1)', () async {
    const place = DraftLocation(
      address: 'Almaty, Kok-Zhailau',
      placeId: 'p-1',
      latitude: 43.1,
      longitude: 77.1,
    );

    final result = (await useCase(
      RestartEventDraftParams(
        ownerId: 'u-1',
        languageCode: 'en',
        location: place,
        now: testNow,
      ),
    )).getOrElse(() => throw StateError('failed'));

    expect(result.draft.location, place);
    expect(result.review.emptyRequired, 6);
  });

  test('an unknown language prefills nothing (BRQ-04 R17)', () async {
    final result = (await useCase(
      RestartEventDraftParams(
        ownerId: 'u-1',
        languageCode: 'de',
        now: testNow,
      ),
    )).getOrElse(() => throw StateError('failed'));

    expect(result.draft.languages, isEmpty);
  });

  test('a failing clear is not shown (BRQ-04 S1.1)', () async {
    when(
      () => drafts.clear(any()),
    ).thenAnswer((_) async => const Left(UnknownFailure(source: 'store')));

    final result = await useCase(
      RestartEventDraftParams(
        ownerId: 'u-1',
        languageCode: 'ru',
        now: testNow,
      ),
    );

    expect(result.isRight(), isTrue);
  });

  test('never writes the new Draft: nothing is typed yet', () async {
    await useCase(
      RestartEventDraftParams(
        ownerId: 'u-1',
        languageCode: 'ru',
        now: testNow,
      ),
    );

    verifyNever(() => drafts.write(any(), any()));
  });
}
