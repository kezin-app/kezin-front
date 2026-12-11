import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// The declarative root stack for [state].
///
/// A guest (a confirmed empty session) lands on the main shell (BRQ-01
/// R18, S11, AC21); with [signInRequested] the auth flow is stacked over
/// it (AC22), and with [registrationRequested] the registration instead
/// (BRQ-01 S5), both also while the session loads after the sign-in or
/// the registration. Otherwise a failed session without a user keeps the
/// splash, and so does a loading one, unless the last settled state was a
/// confirmed guest ([lastSettledWasGuest]): then the shell stays, with its
/// selected tab, while the session reloads.
///
/// A suspended or banned user sees the restricted state, a user with a
/// deletion request or a deleted one the deletion state (BRQ-01 A19, Story
/// 101.6). A sign-in or refresh refused for a pending deletion
/// ([deletion]) stacks the deletion state over the guest shell instead.
///
/// A signed-in user keeps their screen; only a "Sign in" after the session
/// expired ([signInRequested], Story 101.5) stacks the auth flow over it,
/// with the screen and its form still mounted underneath.
///
/// With [flowPresentedAbove] the auth flow itself is left out: a page pushed
/// over the root hides it, so the `AuthFlowPresenter` puts it on the root
/// router instead. The rest of the stack is what it would be with the flow.
List<PageRouteInfo<dynamic>> clientRoutesForUserState(
  UserState state, {
  required bool signInRequested,
  bool registrationRequested = false,
  AccountDeletionNotice? deletion,
  bool flowPresentedAbove = false,
  bool lastSettledWasGuest = false,
}) {
  final routes = _routesForUserState(
    state,
    lastSettledWasGuest: lastSettledWasGuest,
    signInRequested: signInRequested,
    registrationRequested: registrationRequested,
    deletion: deletion,
  );
  if (!flowPresentedAbove) return routes;
  return [
    for (final route in routes)
      if (route.routeName != AuthWrapperRoute.name &&
          route.routeName != RegistrationRoute.name)
        route,
  ];
}

List<PageRouteInfo<dynamic>> _routesForUserState(
  UserState state, {
  required bool signInRequested,
  required bool registrationRequested,
  required AccountDeletionNotice? deletion,
  required bool lastSettledWasGuest,
}) {
  if (deletion != null && state.user == null) {
    return [
      const MainNavigationRoute(),
      AccountDeletionRoute(dueOn: deletion.dueOn, signedIn: false),
    ];
  }

  final user = state.user;
  if (user != null) {
    return [
      switch (user.status) {
        UserStatus.suspended || UserStatus.banned => AccountRestrictedRoute(
          restriction:
              user.restriction ?? AccountRestriction(status: user.status),
        ),
        UserStatus.deletionRequested => AccountDeletionRoute(),
        UserStatus.deleted => AccountDeletionRoute(isDeleted: true),
        UserStatus.active => const MainNavigationRoute(),
      },
      if (signInRequested) const AuthWrapperRoute(),
    ];
  }

  // Sign-in or registration completed and the session is loading: keep
  // the shell (and its selected tab) under the flow until the user
  // appears.
  if (state.status.isLoading) {
    if (registrationRequested) {
      return const [MainNavigationRoute(), RegistrationRoute()];
    }
    if (signInRequested) {
      return const [MainNavigationRoute(), AuthWrapperRoute()];
    }
  }

  if (state.status.isLoading && lastSettledWasGuest) {
    return const [MainNavigationRoute()];
  }

  if (state.status.isInitial ||
      state.status.isLoading ||
      state.status.isError) {
    return const [SplashRoute()];
  }

  return [
    const MainNavigationRoute(),
    if (registrationRequested)
      const RegistrationRoute()
    else if (signInRequested)
      const AuthWrapperRoute(),
  ];
}
