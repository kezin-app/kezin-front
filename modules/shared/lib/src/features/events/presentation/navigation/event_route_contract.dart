import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the page of the event [eventId] (BRQ-01 AC2, S8): from a card of
/// the feed (Story 103.3), a deep link (Story 103.8), a notification or the
/// user's plans. Guests and users open the same page; an event that is
/// unknown, hidden or unavailable shows "Event not found" there. The events
/// module owns the screen; the client app registers the opener.
class EventRouteContract extends ClientRouteContract {
  const EventRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
