import 'package:client_events/src/features/event_editor/domain/entities/place_event.dart';
import 'package:equatable/equatable.dart';

/// One page of the upcoming events at a place, nearest start first.
class PlaceEventsPage extends Equatable {
  const PlaceEventsPage({
    required this.events,
    required this.page,
    required this.hasNext,
    required this.total,
  });

  final List<PlaceEvent> events;
  final int page;
  final bool hasNext;

  /// All upcoming events at the place the viewer may see.
  final int total;

  @override
  List<Object?> get props => [events, page, hasNext, total];
}
