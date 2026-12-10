import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/src/testing/client_test_router.dart';
import 'package:core/core_navigation/core_navigation_bloc.dart';
import 'package:flutter/widgets.dart';

/// The generated texts of `client_profile` for [locale]: tests look labels up
/// here instead of writing UI strings.
Future<ClientProfileLocalizations> loadProfileL10n(Locale locale) =>
    ClientProfileLocalizations.delegate.load(locale);

/// What a screen asked the shell to do through the navigation bloc.
extension AccountShellCommands on ClientTestRouter {
  /// Sign-out was requested (`CoreNavigationEvent.loggedOut`).
  bool get signOutRequested => coreNavigation.state.pendingCommands.any(
    (command) => command is LoggedOutNavigationCommand,
  );

  /// A reload of the account state was requested
  /// (`CoreNavigationEvent.refreshUser`).
  bool get userRefreshRequested => coreNavigation.state.pendingCommands.any(
    (command) => command is RefreshUserNavigationCommand,
  );
}
