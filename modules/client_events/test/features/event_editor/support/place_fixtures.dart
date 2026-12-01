import 'package:client_events/src/features/event_editor/domain/entities/place_details.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';

PlaceSummary nature({String id = 'n-1', String? availability}) => PlaceSummary(
  id: id,
  name: 'Kok-Zhailau',
  isNature: true,
  kindLabel: 'Mountain',
  district: 'Medeu',
  addressText: 'Almaty, Kok-Zhailau',
  latitude: 43.2,
  longitude: 77,
  shortDescription: 'A plateau above the city.',
  access: const PlaceAccess(
    seasonText: 'May to October',
    entryText: 'Free entry',
    passRequired: true,
  ),
  availability: availability,
  checkedAt: '2026-11-12',
  upcomingEvents: 3,
);

PlaceSummary venue({String id = 'v-1'}) => PlaceSummary(
  id: id,
  name: 'Tea House',
  isNature: false,
  kindLabel: 'Cafe',
  addressText: 'Abay 10',
  hours: const PlaceDayHours(
    isClosed: false,
    intervals: [PlaceInterval(opens: '10:00', closes: '24:00')],
  ),
);

PlaceDetails details() => PlaceDetails(
  summary: nature(),
  description: 'Long description.',
  howToGet: 'Take bus 12.',
  tips: 'Bring water.',
  weeklyHours: const {
    1: [PlaceInterval(opens: '09:00', closes: '18:00')],
  },
);

extension PlaceDetailsFixture on PlaceDetails {
  PlaceDetails copyWithSummary(PlaceSummary summary) => PlaceDetails(
    summary: summary,
    description: description,
    howToGet: howToGet,
    tips: tips,
    weeklyHours: weeklyHours,
  );
}
