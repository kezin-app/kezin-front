import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:equatable/equatable.dart';

/// The organizer block of the page: public stats. On the event page it opens
/// the organizer's profile, or the registration wall for a guest (BRQ-02 S1
/// step 3, AC13; BRQ-03 A6).
class EventOrganizerInfo extends Equatable {
  const EventOrganizerInfo({
    required this.userId,
    required this.name,
    required this.isCommercial,
    required this.eventsCreated,
    required this.eventsAttended,
    this.avatar,
    this.attendanceRatePercent,
    this.isDeleted = false,
  });

  final String userId;
  final String name;
  final EventImage? avatar;
  final bool isCommercial;
  final int eventsCreated;
  final int eventsAttended;

  /// Null until 3 recorded events: shown as "—" (BRQ-02 R3).
  final int? attendanceRatePercent;

  /// A deleted account has no profile to open.
  final bool isDeleted;

  @override
  List<Object?> get props => [
    userId,
    name,
    avatar,
    isCommercial,
    eventsCreated,
    eventsAttended,
    attendanceRatePercent,
    isDeleted,
  ];
}
