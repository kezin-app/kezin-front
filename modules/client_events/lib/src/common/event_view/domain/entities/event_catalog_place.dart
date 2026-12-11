import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_place_hours.dart';
import 'package:equatable/equatable.dart';

/// The catalog place of an event: name, kind, the hours of the event date
/// and the number of upcoming events there (BRQ-04 S7 step 6, AC18).
class EventCatalogPlace extends Equatable {
  const EventCatalogPlace({
    required this.name,
    this.kindLabel,
    this.cover,
    this.hours,
    this.upcomingEvents,
  });

  final String name;

  /// Localized, for example "Nature · park".
  final String? kindLabel;
  final EventImage? cover;
  final EventPlaceHours? hours;

  /// Upcoming events at the place; null when the server does not say.
  final int? upcomingEvents;

  @override
  List<Object?> get props => [name, kindLabel, cover, hours, upcomingEvents];
}
