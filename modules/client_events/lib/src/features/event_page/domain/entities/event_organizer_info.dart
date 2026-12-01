import 'package:client_events/src/features/event_page/domain/entities/event_image.dart';
import 'package:equatable/equatable.dart';

/// The organizer block of the page: public stats only. It never links to a
/// profile here (BRQ-03 AC10).
class EventOrganizerInfo extends Equatable {
  const EventOrganizerInfo({
    required this.name,
    required this.isCommercial,
    required this.eventsCreated,
    required this.eventsAttended,
    this.avatar,
    this.attendanceRatePercent,
  });

  final String name;
  final EventImage? avatar;
  final bool isCommercial;
  final int eventsCreated;
  final int eventsAttended;

  /// Null until 3 recorded events: shown as "—" (BRQ-02 R3).
  final int? attendanceRatePercent;

  @override
  List<Object?> get props => [
    name,
    avatar,
    isCommercial,
    eventsCreated,
    eventsAttended,
    attendanceRatePercent,
  ];
}
