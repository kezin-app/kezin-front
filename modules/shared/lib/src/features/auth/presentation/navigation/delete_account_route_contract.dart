import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Why the account is being deleted (`reason` of
/// `users_request_account_deletion`, BRQ-02 S5, A7).
enum DeleteAccountReason {
  /// "Delete account" in Settings.
  userRequest,

  /// The user unticked consent C1 (personal data): withdrawing it is treated
  /// as account deletion after a confirmation (BRQ-02 A7, BRQ-01 R9).
  consentWithdrawn,
}

/// Opens the flow that deletes the account: the consequences, then the
/// confirmation (BRQ-02 S5, AC8). The profile module owns the screen; the
/// client app registers the opener and, when the deletion is requested,
/// ends the session and shows the deletion-pending state (BRQ-01 A19, which
/// `AccountDeletionRouteContract` opens).
class DeleteAccountRouteContract extends ClientRouteContract {
  const DeleteAccountRouteContract({
    this.reason = DeleteAccountReason.userRequest,
  });

  final DeleteAccountReason reason;

  @override
  List<Object?> get props => [reason];
}
