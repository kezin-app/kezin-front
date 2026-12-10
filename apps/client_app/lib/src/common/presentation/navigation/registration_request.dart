import 'package:flutter/foundation.dart';

/// The declarative "registration requested" flag of the root router: while
/// it is set, a guest whose identity has no account sees the registration
/// (BRQ-01 S5) stacked over the main shell instead of the sign-in flow.
/// Popping it clears it; a user appearing completes it. The registration
/// token stays in the `RegistrationTokenHolder`.
class RegistrationRequest {
  final ValueNotifier<bool> _requested = ValueNotifier(false);
  final ValueNotifier<int> _completions = ValueNotifier(0);

  /// Whether the registration is stacked over the shell.
  ValueListenable<bool> get requested => _requested;

  /// Counts the registrations that created an account; the shell opens
  /// the Feed on each (Story 101.3, D6).
  ValueListenable<int> get completions => _completions;

  /// Stacks the registration over the shell.
  void request() => _requested.value = true;

  /// Removes the registration from the stack.
  void clear() => _requested.value = false;

  /// The registered user appeared: removes the registration and reports a
  /// completion.
  void complete() {
    _requested.value = false;
    _completions.value++;
  }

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
    _completions.dispose();
  }
}
