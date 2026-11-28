import 'package:flutter/foundation.dart';

/// What the deletion state shows (BRQ-01 A19, Story 101.6, D4).
@immutable
class AccountDeletionNotice {
  const AccountDeletionNotice({this.dueOn});

  /// The date the account will be deleted; null when not known.
  final DateTime? dueOn;

  @override
  bool operator ==(Object other) =>
      other is AccountDeletionNotice && other.dueOn == dueOn;

  @override
  int get hashCode => dueOn.hashCode;
}

/// The declarative "deletion state requested" flag of the root router:
/// while it is set, the deletion-pending state is stacked over the guest
/// shell, because a sign-in or a refresh was refused for a pending
/// deletion. Closing it ("Back to the app") or a user signing in clears it.
class AccountDeletionRequest {
  final ValueNotifier<AccountDeletionNotice?> _notice = ValueNotifier(null);

  /// The state to show; null when none is requested.
  ValueListenable<AccountDeletionNotice?> get notice => _notice;

  /// Stacks the deletion state over the shell.
  void request({DateTime? dueOn}) =>
      _notice.value = AccountDeletionNotice(dueOn: dueOn);

  /// Removes the deletion state from the stack.
  void clear() => _notice.value = null;

  void dispose() => _notice.dispose();
}
