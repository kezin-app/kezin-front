import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens one of the user's requests (BRQ-02 S8 steps 1 and 4, A18): from a
/// push or in-app notification, a deep link or the My requests list. A guest
/// meets the registration wall first and the same request opens after
/// sign-in (Story 101.7). The profile module owns the screen; the client app
/// registers the opener.
class RequestRouteContract extends ClientRouteContract {
  const RequestRouteContract(this.requestId);

  final String requestId;

  @override
  List<Object?> get props => [requestId];
}

/// Opens the list "My requests" (BRQ-02 S8 step 2).
class MyRequestsRouteContract extends ClientRouteContract {
  const MyRequestsRouteContract();
}
