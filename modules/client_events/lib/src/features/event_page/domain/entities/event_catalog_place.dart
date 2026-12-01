import 'package:client_events/src/features/event_page/domain/entities/event_image.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_place_hours.dart';
import 'package:equatable/equatable.dart';

/// The catalog place of an event: name, kind and the hours of the event
/// date (BRQ-04 S7 step 6, AC18).
class EventCatalogPlace extends Equatable {
  const EventCatalogPlace({
    required this.name,
    this.kindLabel,
    this.cover,
    this.hours,
  });

  final String name;

  /// Localized, for example "Nature · park".
  final String? kindLabel;
  final EventImage? cover;
  final EventPlaceHours? hours;

  @override
  List<Object?> get props => [name, kindLabel, cover, hours];
}
