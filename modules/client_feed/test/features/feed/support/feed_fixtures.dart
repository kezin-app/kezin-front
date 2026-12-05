import 'package:client_feed/src/features/feed/domain/entities/feed_card.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_image.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_organizer.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_page.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_viewer_status.dart';

/// A card as the backend returns it for a guest.
Map<String, Object?> cardJson({
  String id = 'e-1',
  String group = 'today',
  Map<String, Object?>? viewer,
  bool isFull = false,
  int joined = 4,
}) => <String, Object?>{
  'event_id': id,
  'type': 'public',
  'state': 'published',
  'title': 'Sunday hike $id',
  // 2026-12-06 08:00 in Almaty (UTC+5).
  'start_at': '2026-12-06T03:00:00Z',
  'end_at': '2026-12-06T08:00:00Z',
  'time_group': group,
  'cover': <String, Object?>{
    'media_id': 'm-1',
    'url': '/media/hike.jpg',
    'alt_text': 'The trail',
    'width': 800,
    'height': 600,
  },
  'category': <String, Object?>{'id': 'c-1', 'name': 'Hiking'},
  'city': <String, Object?>{'id': 'ci-1', 'name': 'Almaty'},
  'district': <String, Object?>{'id': 'd-1', 'name': 'Medeu'},
  'location_label': 'Kok-Zhailau',
  'capacity': 12,
  'joined_count': joined,
  'seats_left': 12 - 1 - joined,
  'is_full': isFull,
  'restriction_label': '18–35',
  'organizer': <String, Object?>{
    'person': <String, Object?>{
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
  'viewer': ?viewer,
};

Map<String, Object?> pageJson(
  List<Map<String, Object?>> items, {
  int page = 1,
  bool hasNext = false,
}) => <String, Object?>{
  'items': items,
  'pagination': <String, Object?>{
    'page': page,
    'limit': 20,
    'total_items': items.length,
    'total_pages': hasNext ? page + 1 : page,
    'has_next': hasNext,
    'has_previous': page > 1,
  },
};

FeedCard feedCard({
  String id = 'e-1',
  FeedTimeGroup group = FeedTimeGroup.today,
  bool isFull = false,
  bool isCancelled = false,
  int joined = 4,
  FeedViewerStatus viewerStatus = FeedViewerStatus.none,
  int? waitlistPosition,
  bool withCover = true,
  FeedOrganizer? organizer = const FeedOrganizer(
    userId: 'u-9',
    name: 'Aida Nur',
    isCommercial: true,
    eventsCreated: 6,
    attendanceRatePercent: 80,
  ),
}) => FeedCard(
  eventId: id,
  title: 'Sunday hike $id',
  startAt: DateTime.utc(2026, 12, 6, 3),
  endAt: DateTime.utc(2026, 12, 6, 8),
  group: group,
  cover: withCover
      ? const FeedImage(url: '/media/hike.jpg', altText: 'The trail')
      : null,
  categoryName: 'Hiking',
  cityName: 'Almaty',
  districtName: 'Medeu',
  locationLabel: 'Kok-Zhailau',
  capacity: 12,
  joinedCount: joined,
  isFull: isFull,
  isCancelled: isCancelled,
  restrictionLabel: '18–35',
  organizer: organizer,
  viewerStatus: viewerStatus,
  waitlistPosition: waitlistPosition,
);

FeedPage feedPage(
  List<FeedCard> cards, {
  int page = 1,
  bool hasNext = false,
  bool fromCache = false,
}) => FeedPage(
  events: cards,
  page: page,
  hasNext: hasNext,
  fromCache: fromCache,
);

/// The organizer of the fixtures, in the variants the tests need.
class FeedOrganizerFixture {
  const FeedOrganizerFixture();

  /// Fewer than 3 recorded events: no attendance rate, not Commercial.
  FeedOrganizer get withoutRate => const FeedOrganizer(
    userId: 'u-8',
    name: 'Aida Nur',
    isCommercial: false,
    eventsCreated: 1,
  );
}
