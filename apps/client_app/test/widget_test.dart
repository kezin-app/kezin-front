import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/config/router/client_app_router.dart';
import 'package:client_app/src/common/presentation/navigation/client_root_route_resolver.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

List<String> _names(
  UserState state, {
  bool signInRequested = false,
  bool registrationRequested = false,
}) => [
  for (final PageRouteInfo<dynamic> route in clientRoutesForUserState(
    state,
    signInRequested: signInRequested,
    registrationRequested: registrationRequested,
  ))
    route.routeName,
];

void main() {
  test('keeps recoverable session failures away from auth', () {
    const failure = UnknownFailure(source: 'test');

    expect(_names(const UserState()), [SplashRoute.name]);
    expect(
      _names(const UserState(status: StateStatus.loading())),
      [SplashRoute.name],
    );
    expect(
      _names(
        const UserState(status: StateStatus.error(failure)),
        signInRequested: true,
      ),
      [SplashRoute.name],
    );
  });

  test('opens the shell for a guest (BRQ-01 R18, AC21)', () {
    expect(
      _names(const UserState(status: StateStatus.success())),
      [MainNavigationRoute.name],
    );
  });

  test('stacks the auth flow over the shell on request (AC22)', () {
    expect(
      _names(
        const UserState(status: StateStatus.success()),
        signInRequested: true,
      ),
      [MainNavigationRoute.name, AuthWrapperRoute.name],
    );
  });

  test('stacks the registration instead of sign-in (BRQ-01 S5)', () {
    expect(
      _names(
        const UserState(status: StateStatus.success()),
        registrationRequested: true,
      ),
      [MainNavigationRoute.name, RegistrationRoute.name],
    );
  });

  test('keeps the shell under the registration while the session loads', () {
    expect(
      _names(
        const UserState(status: StateStatus.loading()),
        registrationRequested: true,
      ),
      [MainNavigationRoute.name, RegistrationRoute.name],
    );
  });

  test('keeps the shell under the flow while the session loads', () {
    expect(
      _names(
        const UserState(status: StateStatus.loading()),
        signInRequested: true,
      ),
      [MainNavigationRoute.name, AuthWrapperRoute.name],
    );
  });

  test('opens the main shell for an active configured user', () {
    expect(
      _names(UserState(user: _user(), status: const StateStatus.success())),
      [MainNavigationRoute.name],
    );
  });

  test('keeps the shell under the sign-in after the session expired', () {
    expect(
      _names(
        UserState(user: _user(), status: const StateStatus.success()),
        signInRequested: true,
      ),
      [MainNavigationRoute.name, AuthWrapperRoute.name],
    );
  });

  test('opens registration for a user without profile data', () {
    expect(
      _names(
        UserState(
          user: _user(isUserDataUploaded: false),
          status: const StateStatus.success(),
        ),
      ),
      [UserDataRegistrationRoute.name],
    );
  });
}

User _user({bool isUserDataUploaded = true}) => User(
  id: 'user-1',
  email: 'user@example.com',
  role: UserRole.user,
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
  isUserDataUploaded: isUserDataUploaded,
);
