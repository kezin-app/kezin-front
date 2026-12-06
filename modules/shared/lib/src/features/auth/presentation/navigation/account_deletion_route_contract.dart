import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the deletion-pending state over the app when a sign-in is
/// refused with `ACCOUNT_DELETION_PENDING` (BRQ-01 A19, Story 101.6, D4).
class AccountDeletionRouteContract extends ClientRouteContract {
  const AccountDeletionRouteContract({this.dueOn});

  /// The date the account will be deleted; null when the backend sent none.
  final DateTime? dueOn;

  @override
  List<Object?> get props => [dueOn];
}
