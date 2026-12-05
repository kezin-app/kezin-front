import 'package:client_feed/src/features/feed/domain/entities/feed_image.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_organizer.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_time_group.dart';
import 'package:client_feed/src/features/feed/domain/entities/feed_viewer_status.dart';
import 'package:equatable/equatable.dart';

/// One card of the feed (BRQ-03 S1.4, 4.7): no participant data.
class FeedCard extends Equatable {
  const FeedCard({
    required this.eventId,
    required this.title,
    required this.startAt,
    required this.group,
    this.endAt,
    this.cover,
    this.categoryName,
    this.cityName,
    this.districtName,
    this.locationLabel,
    this.capacity,
    this.joinedCount,
    this.isFull = false,
    this.isCancelled = false,
    this.restrictionLabel,
    this.organizer,
    this.viewerStatus = FeedViewerStatus.none,
    this.waitlistPosition,
    this.isSaved,
  });

  final String eventId;
  final String title;
  final DateTime startAt;
  final DateTime? endAt;
  final FeedTimeGroup group;
  final FeedImage? cover;
  final String? categoryName;
  final String? cityName;
  final String? districtName;

  /// The place name or the start of its address.
  final String? locationLabel;
  final int? capacity;

  /// Joined participants, the organizer excluded.
  final int? joinedCount;
  final bool isFull;
  final bool isCancelled;
  final String? restrictionLabel;
  final FeedOrganizer? organizer;
  final FeedViewerStatus viewerStatus;
  final int? waitlistPosition;

  /// Whether the viewer saved the event (Q-SAVE); null for a guest, whose
  /// card has no viewer state.
  final bool? isSaved;

  /// People going, the organizer included (D-4): `joined_count + 1`.
  int? get participants {
    final joined = joinedCount;
    return joined == null ? null : joined + 1;
  }

  /// Seats left, never below 0 (capacity counts the organizer).
  int? get seatsLeft {
    final capacity = this.capacity;
    final participants = this.participants;
    if (capacity == null || participants == null) return null;
    final left = capacity - participants;
    return left < 0 ? 0 : left;
  }

  @override
  List<Object?> get props => [
    eventId,
    title,
    startAt,
    endAt,
    group,
    cover,
    categoryName,
    cityName,
    districtName,
    locationLabel,
    capacity,
    joinedCount,
    isFull,
    isCancelled,
    restrictionLabel,
    organizer,
    viewerStatus,
    waitlistPosition,
    isSaved,
  ];
}
