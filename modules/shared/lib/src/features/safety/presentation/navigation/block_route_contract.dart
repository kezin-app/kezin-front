import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the confirmation to block [userId] (BRQ-11 S3, R6; BRQ-09 S3):
/// from a profile, a participant row or a chat message. The safety module
/// owns the screen; the client app registers the opener. The caller never
/// offers it for the user's own account.
class BlockRouteContract extends ClientRouteContract {
  const BlockRouteContract({
    required this.userId,
    required this.name,
    this.avatarUrl,
  });

  final String userId;
  final String name;
  final String? avatarUrl;

  @override
  List<Object?> get props => [userId, name, avatarUrl];
}

/// Opens Settings, Blocked users, with "Unblock" (BRQ-11 S3 step 2).
class BlockedUsersRouteContract extends ClientRouteContract {
  const BlockedUsersRouteContract();
}
