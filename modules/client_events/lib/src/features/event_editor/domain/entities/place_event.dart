import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:equatable/equatable.dart';

/// What the viewer is in an event of the place page.
enum PlaceEventViewerStatus { none, going, pending, waitlisted }

/// The organizer on the card of a [PlaceEvent]: public stats only.
class PlaceEventOrganizer extends Equatable {
  const PlaceEventOrganizer({
    required this.userId,
    required this.name,
    this.avatar,
    this.isCommercial = false,
    this.eventsCreated = 0,
    this.attendanceRatePercent,
  });

  final String userId;
  final String name;
  final EventImage? avatar;
  final bool isCommercial;
  final int eventsCreated;

  /// Null until 3 recorded events: shown as "—" (BRQ-02 R3).
  final int? attendanceRatePercent;

  @override
  List<Object?> get props => [
    userId,
    name,
    avatar,
    isCommercial,
    eventsCreated,
    attendanceRatePercent,
  ];
}

/// An upcoming event at a catalog place (BRQ-04 R24), as its card shows it.
class PlaceEvent extends Equatable {
  const PlaceEvent({
    required this.eventId,
    required this.title,
    required this.startAt,
    this.cover,
    this.categoryName,
    this.locationLabel,
    this.restrictionLabel,
    this.capacity,
    this.joinedCount,
    this.isFull = false,
    this.organizer,
    this.viewerStatus = PlaceEventViewerStatus.none,
    this.waitlistPosition,
    this.isSaved = false,
  });

  final String eventId;
  final String title;
  final DateTime startAt;
  final EventImage? cover;
  final String? categoryName;
  final String? locationLabel;
  final String? restrictionLabel;
  final int? capacity;

  /// Joined participants, the organizer excluded.
  final int? joinedCount;
  final bool isFull;
  final PlaceEventOrganizer? organizer;
  final PlaceEventViewerStatus viewerStatus;
  final int? waitlistPosition;
  final bool isSaved;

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
    cover,
    categoryName,
    locationLabel,
    restrictionLabel,
    capacity,
    joinedCount,
    isFull,
    organizer,
    viewerStatus,
    waitlistPosition,
    isSaved,
  ];
}
