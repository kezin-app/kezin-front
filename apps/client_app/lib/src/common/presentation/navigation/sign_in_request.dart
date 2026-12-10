import 'package:flutter/foundation.dart';

/// The declarative "sign-in requested" flag of the root router: while it
/// is set, a guest sees the auth flow stacked over the main shell (BRQ-01
/// R18, AC22). Closing the flow or a user appearing clears it. It keeps no
/// pending destination or action (Story 101.7).
class SignInRequest {
  final ValueNotifier<bool> _requested = ValueNotifier(false);

  /// Whether the auth flow is stacked over the shell.
  ValueListenable<bool> get requested => _requested;

  /// Stacks the auth flow over the shell.
  void request() => _requested.value = true;

  /// Removes the auth flow from the stack.
  void clear() => _requested.value = false;

  final ValueNotifier<int> _accountEpoch = ValueNotifier(0);

  /// Changes each time another account signed in over a stale screen (Story
  /// 101.5): the root stack is rebuilt, so nothing of the previous account
  /// stays mounted.
  ValueListenable<int> get accountEpoch => _accountEpoch;

  void resetForNewAccount() => _accountEpoch.value++;

  final ValueNotifier<bool> _presentedAbove = ValueNotifier(false);

  /// Whether the flow is presented above the pages pushed over the root
  /// (by the `AuthFlowPresenter`) instead of in the declarative root stack,
  /// which such a page hides.
  ValueListenable<bool> get presentedAbove => _presentedAbove;

  // ignore: use_setters_to_change_properties, a command of the presenter.
  void presentAbove({required bool above}) => _presentedAbove.value = above;

  void dispose() {
    _presentedAbove.dispose();
    _requested.dispose();
    _accountEpoch.dispose();
  }
}
