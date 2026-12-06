import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens «Ссылка-приглашение» of the Private Event [eventId] (BRQ-07 S3,
/// R11): create, limit, copy, share, regenerate and revoke the link. Only the
/// Organizer of a Private Event before its start meets it, from the event
/// menu «Действия» (Story 105.5). The events module owns the screen; the
/// client app registers the opener.
class PrivateLinkRouteContract extends ClientRouteContract {
  const PrivateLinkRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
