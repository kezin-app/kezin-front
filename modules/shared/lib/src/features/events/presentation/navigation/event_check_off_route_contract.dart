import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens «Кто был» (BRQ-06 S2, Story 108.4) of the event [eventId] for its
/// Organizer: tick who came, untick mistakes, read-only after end + 24 h.
/// The event page and My events (Story 107.1, 107.2 «Отметить, кто был»)
/// offer it only while an opener is registered; the attendance module owns
/// the screen and the client app registers the opener.
class EventCheckOffRouteContract extends ClientRouteContract {
  const EventCheckOffRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
