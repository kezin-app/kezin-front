import 'package:client_events/src/features/event_editor/data/repositories/local_event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_editor_fixtures.dart';

class _MemoryStorage implements LocalStorage {
  final Map<String, String> values = {};
  bool failWrites = false;

  @override
  Future<void> write({required String key, required String value}) async {
    if (failWrites) throw StateError('disk full');
    values[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> delete({required String key}) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();

  @override
  Future<bool> containsKey({required String key}) async =>
      values.containsKey(key);

  @override
  Future<Map<String, String>> readAll() async => values;
}

void main() {
  late _MemoryStorage storage;
  late LocalEventDraftRepository repository;

  setUp(() {
    storage = _MemoryStorage();
    repository = LocalEventDraftRepository(storage);
  });

  test('a Draft survives a round trip with every field', () async {
    final draft = validDraft().copyWith(
      photos: const [
        DraftPhoto(mediaId: 'm-1', url: 'https://x/1.jpg', altText: 'Summit'),
      ],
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
      restriction: const DraftRestriction(
        ageMin: 18,
        ageMax: 40,
        gender: DraftGender.male,
        justification: DraftJustification.comfortAndTrust,
      ),
    );

    await repository.write('user-1', draft);
    final read = await repository.read('user-1');

    expect(read.getOrElse(() => null), draft);
  });

  test('another user does not see the Draft (R12)', () async {
    await repository.write('user-1', validDraft());

    expect(
      (await repository.read('user-2')).getOrElse(validDraft),
      isNull,
    );
  });

  test('no Draft reads as null', () async {
    expect(
      (await repository.read('user-1')).getOrElse(validDraft),
      isNull,
    );
  });

  test('an unreadable value reads as no Draft', () async {
    storage.values[LocalEventDraftRepository.keyOf('user-1')] = '{not json';

    expect(
      (await repository.read('user-1')).getOrElse(validDraft),
      isNull,
    );
  });

  test('an unknown option value reads as unset', () async {
    storage.values[LocalEventDraftRepository.keyOf('user-1')] =
        '{"visibility":"hidden","title":"abc","languages":["ru","xx"]}';

    final draft = (await repository.read('user-1')).getOrElse(() => null);

    expect(draft?.visibility, isNull);
    expect(draft?.title, 'abc');
    expect(draft?.languages, {DraftLanguage.ru});
  });

  test('clear forgets the Draft', () async {
    await repository.write('user-1', validDraft());
    await repository.clear('user-1');

    expect(storage.values, isEmpty);
  });

  test('a failing write is a failure, not a throw', () async {
    storage.failWrites = true;

    final result = await repository.write('user-1', validDraft());

    expect(result.isLeft(), isTrue);
  });
}
