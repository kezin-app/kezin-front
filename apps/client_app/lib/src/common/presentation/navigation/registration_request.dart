import 'package:flutter/foundation.dart';

/// The declarative "registration requested" flag of the root router: while
/// it is set, a guest whose number has no account sees the registration
/// entry stacked over the main shell instead of the sign-in flow (Story
/// 101.2, D5). Popping it or a user appearing clears it; the registration
/// token stays in the `RegistrationTokenHolder`.
class RegistrationRequest {
  final ValueNotifier<bool> _requested = ValueNotifier(false);

  /// Whether the registration entry is stacked over the shell.
  ValueListenable<bool> get requested => _requested;

  /// Stacks the registration entry over the shell.
  void request() => _requested.value = true;

  /// Removes the registration entry from the stack.
  void clear() => _requested.value = false;

  void dispose() => _requested.dispose();
}
