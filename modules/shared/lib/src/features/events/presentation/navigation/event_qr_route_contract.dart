import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the full-screen QR code of the event [eventId] for its Organizer
/// (BRQ-06 S1 step 1, Story 108.1). The event page offers it inside the QR
/// window; the attendance module owns the screen and the client app
/// registers the opener.
class EventQrRouteContract extends ClientRouteContract {
  const EventQrRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
