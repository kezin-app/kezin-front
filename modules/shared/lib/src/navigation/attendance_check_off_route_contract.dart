import 'package:shared/src/navigation/client_route_contract.dart';

/// Opens "Who was there" of the event [eventId], where the Organizer records
/// who came (BRQ-06 S2; BRQ-10 S4 step 3, A12): from the check-off reminder
/// N15 and its center item. Read-only after the event end + 24 h. The
/// attendance module owns the screen and registers the opener; until it
/// does, the client app opens the event page instead (Story 110.1, D3).
class AttendanceCheckOffRouteContract extends ClientRouteContract {
  const AttendanceCheckOffRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
