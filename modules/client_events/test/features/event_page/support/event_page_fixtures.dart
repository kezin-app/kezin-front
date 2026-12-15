import 'package:client_events/src/common/event_view/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_place_hours.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_skill_level.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/entities/reliability_restriction_notice.dart';

/// What the backend returns for a guest: a Public Event with an Event
/// Location and a Meeting Point.
Map<String, Object?> guestEventJson() => {
  'event_id': 'e-1',
  'audience': 'guest',
  'type': 'public',
  'state': 'published',
  'title': 'Sunday hike to Kok-Zhailau',
  'description': 'An easy hike with a picnic on top. Bring water.',
  'category': {'id': 'c-1', 'name': 'Hiking'},
  'languages': ['ru', 'kk'],
  'start_at': '2026-12-06T03:00:00Z',
  'end_at': '2026-12-06T08:00:00Z',
  'location': {
    'address': {
      'text': 'Kok-Zhailau, Almaty',
      'point': {'lat': 43.19, 'lng': 77.05},
    },
    'city': {'id': 'ci-1', 'name': 'Almaty'},
    'district': {'id': 'd-1', 'name': 'Medeu'},
    'place': null,
  },
  'meeting_point': {
    'address': {
      'text': 'Medeu parking',
      'point': {'lat': 43.15, 'lng': 77.06},
    },
    'note': 'at the main gate',
  },
  'capacity': 12,
  'joined_count': 4,
  'seats_left': 7,
  'is_full': false,
  'join_policy': 'open',
  'restriction': {'label': '18–35', 'justification_text': 'Sport'},
  'attributes': {
    'skill_level': 'beginner',
    'equipment': 'Trekking shoes',
    'cost_outside': null,
  },
  'photos': [
    {
      'media_id': 'm-1',
      'url': '/media/hike.jpg',
      'alt_text': 'The trail',
      'width': 800,
      'height': 600,
    },
  ],
  'organizer': {
    'person': {
      'user_id': 'u-9',
      'display_name': 'Aida Nur',
      'avatar': null,
      'is_deleted': false,
    },
    'is_commercial': true,
    'events_created': 6,
    'events_attended': 11,
    'attendance_rate_percent': 80,
    'cancellations_90d': 0,
    'force_majeure_cancellations_90d': 0,
  },
  'cancellation': null,
};

EventPageDetail eventDetail({
  EventLifecycle state = EventLifecycle.published,
  int? joinedCount = 4,
  int? capacity = 12,
  bool isFull = false,
  bool waitlistOpen = true,
  EventMapPoint? meetingPoint = const EventMapPoint(
    address: 'Medeu parking',
    latitude: 43.15,
    longitude: 77.06,
    note: 'at the main gate',
  ),
  EventCatalogPlace? place,
  EventOrganizerInfo? organizer = const EventOrganizerInfo(
    userId: 'u-9',
    name: 'Aida Nur',
    isCommercial: true,
    eventsCreated: 6,
    eventsAttended: 11,
    attendanceRatePercent: 80,
  ),
  String? cancelReasonLabel,
  String? cancelReasonText,
  String? returnReason,
  EventViewer? viewer,
  DateTime? startAt,
  String audience = '',
}) => EventPageDetail(
  eventId: 'e-1',
  title: 'Sunday hike to Kok-Zhailau',
  state: state,
  description: 'An easy hike with a picnic on top. Bring water.',
  categoryName: 'Hiking',
  languages: const ['ru', 'kk'],
  photos: const [],
  // 2026-12-06 08:00 and 13:00 in Almaty (UTC+5).
  startAt: startAt ?? DateTime.utc(2026, 12, 6, 3),
  endAt: DateTime.utc(2026, 12, 6, 8),
  cityName: 'Almaty',
  districtName: 'Medeu',
  location: const EventMapPoint(
    address: 'Kok-Zhailau, Almaty',
    latitude: 43.19,
    longitude: 77.05,
  ),
  meetingPoint: meetingPoint,
  place: place,
  capacity: capacity,
  joinedCount: joinedCount,
  isFull: isFull,
  waitlistOpen: waitlistOpen,
  restrictionLabel: '18–35',
  skillLevel: EventSkillLevel.beginner,
  equipment: 'Trekking shoes',
  organizer: organizer,
  cancelReasonLabel: cancelReasonLabel,
  cancelReasonText: cancelReasonText,
  returnReason: returnReason,
  viewer: viewer,
  audience: audience,
  categoryId: 'c-1',
  eventType: 'public',
);

const catalogPlace = EventCatalogPlace(
  name: 'Medeu rink',
  kindLabel: 'Venue · sports',
  hours: EventPlaceHours(
    isClosed: false,
    intervals: [EventHoursInterval(opens: '10:00', closes: '24:00')],
  ),
);

/// The organizer of the fixtures, in the variants the tests need.
class EventOrganizerInfoFixture {
  const EventOrganizerInfoFixture();

  /// Fewer than 3 recorded events: no attendance rate, not Commercial.
  EventOrganizerInfo get withoutRate => const EventOrganizerInfo(
    userId: 'u-9',
    name: 'Aida Nur',
    isCommercial: false,
    eventsCreated: 1,
    eventsAttended: 0,
  );

  /// The organizer deleted the account: no profile to open.
  EventOrganizerInfo get deleted => const EventOrganizerInfo(
    userId: 'u-9',
    name: 'Deleted account',
    isCommercial: false,
    eventsCreated: 1,
    eventsAttended: 0,
    isDeleted: true,
  );
}

extension CatalogPlaceHours on EventCatalogPlace {
  EventCatalogPlace copyWithHours({
    required bool closed,
    required DateTime checkedAt,
  }) => EventCatalogPlace(
    name: name,
    kindLabel: kindLabel,
    hours: EventPlaceHours(
      isClosed: closed,
      intervals: const [],
      checkedAt: checkedAt,
    ),
  );
}

/// The signed-in viewer's state on the page.
EventViewer viewerState({
  JoinAvailability joinAvailability = JoinAvailability.join,
  bool isSaved = false,
  String? participationStatus,
  int? waitlistPosition,
}) => EventViewer(
  isSaved: isSaved,
  joinAvailability: joinAvailability,
  participationStatus: participationStatus,
  waitlistPosition: waitlistPosition,
);

/// The start of the fixture event: 2026-12-06 08:00 in Almaty.
final fixtureStart = DateTime.utc(2026, 12, 6, 3);

/// The viewer's own participation in the fixture event.
MyParticipation myParticipation({
  ParticipationRelation relation = ParticipationRelation.none,
  ParticipationJoinMode joinMode = ParticipationJoinMode.instant,
  int? waitlistPosition,
  ConfirmationStatus confirmation = ConfirmationStatus.none,
  bool withWindow = true,
  bool lateWithdrawal = false,
  ReliabilityRestrictionNotice? restriction,
}) => MyParticipation(
  eventId: 'e-1',
  relation: relation,
  joinMode: joinMode,
  waitlistPosition: waitlistPosition,
  confirmation: confirmation,
  confirmationOpensAt: withWindow
      ? fixtureStart.subtract(const Duration(hours: 24))
      : null,
  confirmationClosesAt: withWindow ? fixtureStart : null,
  leaveIsLateWithdrawal: lateWithdrawal,
  restriction: restriction,
);
