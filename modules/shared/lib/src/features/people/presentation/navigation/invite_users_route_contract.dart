import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens "Invite" of the event [eventId] (BRQ-07 S4): search Kezin users by
/// display name and send in-app invitations. A signed-in member or the
/// Organizer meets it from the event page. The events module owns the screen;
/// the client app registers the opener.
class InviteUsersRouteContract extends ClientRouteContract {
  const InviteUsersRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
