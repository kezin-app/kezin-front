import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the chat of the event [eventId] (BRQ-09 S1; Story 109.1): from the
/// "Chat" entry of the event page, the chat entry of the event's item in My
/// events (Story 109.3), a push or a center item of N9 (Epic 110).
///
/// A signed-in member sees the chat; a guest is sent to sign-in with the
/// pending action `open_chat` (BRQ-09 AC3). Back returns to where the chat
/// was opened (A12). The chat module owns the screen; the client app
/// registers the opener.
class ChatRouteContract extends ClientRouteContract {
  const ChatRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
