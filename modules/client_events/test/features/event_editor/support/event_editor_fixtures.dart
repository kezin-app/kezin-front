import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';

/// The instant the rules are measured against in tests.
final DateTime testNow = DateTime.utc(2026, 12, 1, 6);

/// A Draft that passes every rule.
EventDraft validDraft() => EventDraft(
  visibility: DraftVisibility.public,
  title: 'Sunday hike',
  description: 'An easy hike with a picnic on top. Bring water.',
  categoryId: 'category-1',
  startAt: DateTime.utc(2026, 12, 5, 8),
  endAt: DateTime.utc(2026, 12, 5, 11),
  location: const DraftLocation(
    address: 'Kok-Zhailau, Almaty',
    placeId: 'place-1',
    placeName: 'Kok-Zhailau',
    latitude: 43.2,
    longitude: 77,
  ),
  capacity: 8,
  languages: const {DraftLanguage.ru},
);
