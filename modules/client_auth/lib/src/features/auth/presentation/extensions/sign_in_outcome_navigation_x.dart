import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Where a completed sign-in goes, the same for SMS and Apple / Google
/// (BRQ-01 S3.4, S4.2).
extension SignInOutcomeNavigationX on BuildContext {
  /// A signed-in account closes the flow (the root resolver drops it once
  /// the user loads, Story 101.2 D6); a new identity opens the
  /// registration (S5), whose token waits in the holder.
  void routeSignInOutcome(SignInOutcome outcome) {
    switch (outcome) {
      case SignedIn():
        read<CoreNavigationBloc>().add(
          const CoreNavigationEvent.authenticated(),
        );
      case RegistrationRequired():
        openClientRoute(const RegistrationRouteContract());
    }
  }
}
