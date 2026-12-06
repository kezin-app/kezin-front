import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the private link [token] (BRQ-07 S5, R6): the restricted view of the
/// Private Event and "Join". Opened by the link router for `/i/{token}`
/// (Story 106.3); the events module owns the screen, the client app registers
/// the opener. The token is a secret: it is never logged or sent to analytics.
class PrivateInviteRouteContract extends ClientRouteContract {
  const PrivateInviteRouteContract(this.token);

  final String token;

  @override
  List<Object?> get props => [token];
}
