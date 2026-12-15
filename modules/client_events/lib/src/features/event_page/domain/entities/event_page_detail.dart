import 'package:client_events/src/common/event_view/domain/entities/event_catalog_place.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_map_point.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_author_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_cost_outside.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_skill_level.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:equatable/equatable.dart';

/// An event as its page shows it (BRQ-01 AC2, FR-012, FR-054). It has no
/// field for participants: a non-member never sees names or avatars.
class EventPageDetail extends Equatable {
  const EventPageDetail({
    required this.eventId,
    required this.title,
    required this.state,
    required this.languages,
    required this.photos,
    this.description,
    this.categoryName,
    this.startAt,
    this.endAt,
    this.cityName,
    this.districtName,
    this.location,
    this.meetingPoint,
    this.place,
    this.capacity,
    this.joinedCount,
    this.isFull = false,
    this.waitlistOpen = false,
    this.restrictionLabel,
    this.skillLevel,
    this.equipment,
    this.costOutside,
    this.organizer,
    this.cancelReasonLabel,
    this.cancelReasonText,
    this.returnReason,
    this.authorActions = const [],
    this.viewer,
    this.categoryId,
    this.eventType,
    this.audience = '',
  });

  final String eventId;
  final String title;
  final EventLifecycle state;
  final String? description;
  final String? categoryName;

  /// Codes: `ru`, `kk`, `en`, `other`.
  final List<String> languages;

  /// The first photo is the cover.
  final List<EventImage> photos;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? cityName;
  final String? districtName;

  /// The Event Location (address and point); null when the view has none.
  final EventMapPoint? location;
  final EventMapPoint? meetingPoint;
  final EventCatalogPlace? place;
  final int? capacity;

  /// Joined participants, the organizer excluded.
  final int? joinedCount;
  final bool isFull;

  /// The waitlist is offered only for an open (not approval) event.
  final bool waitlistOpen;
  final String? restrictionLabel;
  final EventSkillLevel? skillLevel;
  final String? equipment;
  final EventCostOutside? costOutside;
  final EventOrganizerInfo? organizer;
  final String? cancelReasonLabel;

  /// What the Organizer typed for "Other" (BRQ-04 S3).
  final String? cancelReasonText;

  /// Why a moderator returned the event to Draft (BRQ-04 S4.2).
  final String? returnReason;

  /// The rows of the author's «Действия» menu in display order; empty for
  /// anyone but the author (BRQ-04 R15, AC20).
  final List<EventAuthorAction> authorActions;

  /// The signed-in viewer's own state; null for a guest (Story 104.2).
  final EventViewer? viewer;

  /// Anonymous analytics parameters (BRQ-14 R10): the category catalog id and
  /// the event type.
  final String? categoryId;
  final String? eventType;

  /// The view the server answered (`guest`, `public`, `member`, `restricted`,
  /// `organizer`).
  final String audience;

  /// The viewer is the Organizer or a joined participant: the members list and
  /// the private address are theirs (BRQ-05 S6).
  bool get isMemberView => audience == 'member' || isOrganizerView;

  /// The viewer is the Organizer of this event. The server sends no [viewer]
  /// on the Organizer's own page, so the audience says it.
  bool get isOrganizerView => audience == 'organizer';

  /// The viewer is not signed in: no [viewer] state and not the Organizer.
  bool get isGuestView => viewer == null && !isOrganizerView;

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
    state,
    description,
    categoryName,
    languages,
    photos,
    startAt,
    endAt,
    cityName,
    districtName,
    location,
    meetingPoint,
    place,
    capacity,
    joinedCount,
    isFull,
    waitlistOpen,
    restrictionLabel,
    skillLevel,
    equipment,
    costOutside,
    organizer,
    cancelReasonLabel,
    cancelReasonText,
    returnReason,
    viewer,
    categoryId,
    eventType,
    audience,
  ];
}
