import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the in-app QR scanner for the event [eventId] (BRQ-06 S1 step 2,
/// Story 108.2): the event page offers it to a participant, and before the
/// start to a user who may join from the scanner (Story 108.3). The
/// attendance module owns the screen and the client app registers the opener.
class EventScannerRouteContract extends ClientRouteContract {
  const EventScannerRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
