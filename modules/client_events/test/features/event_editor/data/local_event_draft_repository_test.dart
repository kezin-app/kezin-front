import 'package:client_events/src/features/event_editor/data/repositories/local_event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/event_editor_fixtures.dart';

class _MockStorage extends Mock implements LocalStorage {}

void main() {
  late _MockStorage storage;
  late Map<String, String> values;
  late LocalEventDraftRepository repository;

  setUp(() {
    storage = _MockStorage();
    values = {};
    repository = LocalEventDraftRepository(storage);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      values[invocation.namedArguments[#key] as String] =
          invocation.namedArguments[#value] as String;
    });
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (invocation) async => values[invocation.namedArguments[#key]],
    );
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((
      invocation,
    ) async {
      values.remove(invocation.namedArguments[#key]);
    });
  });

  test('a Draft survives a round trip with every field', () async {
    final draft = validDraft().copyWith(
      clientDraftId: 'draft-1',
      photos: const [
        DraftPhoto(
          mediaId: 'm-1',
          url: 'https://x/1.jpg',
          filename: 'summit.jpg',
          sizeBytes: 2048,
        ),
      ],
      photosAltText: 'Summit',
      meetingPoint: const DraftMeetingPoint(
        address: 'Main gate',
        latitude: 43.3,
        longitude: 76.9,
        note: 'By the sign',
      ),
      joinPolicy: DraftJoinPolicy.approval,
      joinPolicyAdjusted: true,
      languages: {DraftLanguage.ru, DraftLanguage.en},
      skillLevel: DraftSkillLevel.beginner,
      equipment: 'Water',
      costOutside: const DraftCostOutside(
        amountKzt: 2500,
        covers: 'Entry ticket',
        howPaid: 'Cash',
      ),
      restriction: const DraftRestriction(
        ageMin: 18,
        ageMax: 40,
        gender: DraftGender.male,
        justification: DraftJustification.comfortAndTrust,
      ),
      savedAt: DateTime.utc(2026, 12, 1, 5, 30),
    );

    await repository.write('user-1', draft);
    final read = await repository.read('user-1');

    expect(read.getOrElse(() => null), draft);
  });

  test('the Draft is kept under the key of its user (R12)', () async {
    await repository.write('user-1', validDraft());

    expect(values.keys, [LocalEventDraftRepository.keyOf('user-1')]);
  });

  test('another user does not see the Draft (R12)', () async {
    await repository.write('user-1', validDraft());

    expect((await repository.read('user-2')).getOrElse(validDraft), isNull);
  });

  test('no Draft reads as null', () async {
    expect((await repository.read('user-1')).getOrElse(validDraft), isNull);
  });

  test('an unreadable value reads as no Draft', () async {
    values[LocalEventDraftRepository.keyOf('user-1')] = '{not json';

    expect((await repository.read('user-1')).getOrElse(validDraft), isNull);
  });

  test('a value that is not an object reads as no Draft', () async {
    values[LocalEventDraftRepository.keyOf('user-1')] = '[1, 2]';

    expect((await repository.read('user-1')).getOrElse(validDraft), isNull);
  });

  test('a storage that cannot be read reads as no Draft', () async {
    when(
      () => storage.read(key: any(named: 'key')),
    ).thenThrow(StateError('keychain locked'));

    final result = await repository.read('user-1');

    expect(result.getOrElse(validDraft), isNull);
  });

  test('an unknown option value reads as unset', () async {
    values[LocalEventDraftRepository.keyOf('user-1')] =
        '{"visibility":"hidden","title":"abc","languages":["ru","xx"]}';

    final draft = (await repository.read('user-1')).getOrElse(() => null);

    expect(draft?.visibility, isNull);
    expect(draft?.title, 'abc');
    expect(draft?.languages, {DraftLanguage.ru});
  });

  test('clear forgets the Draft', () async {
    await repository.write('user-1', validDraft());
    await repository.clear('user-1');

    expect(values, isEmpty);
  });

  test('a failing write is a failure, not a throw', () async {
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(StateError('disk full'));

    final result = await repository.write('user-1', validDraft());

    expect(result.isLeft(), isTrue);
  });

  test('a failing clear is a failure, not a throw', () async {
    when(
      () => storage.delete(key: any(named: 'key')),
    ).thenThrow(StateError('disk full'));

    final result = await repository.clear('user-1');

    expect(result.isLeft(), isTrue);
  });
}
