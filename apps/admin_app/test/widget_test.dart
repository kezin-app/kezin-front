import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/navigation/admin_root_route_resolver.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps recoverable session failures away from auth', () {
    const failure = UnknownFailure(source: 'test');

    expect(
      adminRouteForSessionState(const SessionState()).routeName,
      SplashRoute.name,
    );
    expect(
      adminRouteForSessionState(
        const SessionState(status: StateStatus.loading()),
      ).routeName,
      SplashRoute.name,
    );
    expect(
      adminRouteForSessionState(
        const SessionState(status: StateStatus.error(failure)),
      ).routeName,
      SplashRoute.name,
    );
  });

  test('opens auth only for a confirmed empty session', () {
    expect(
      adminRouteForSessionState(
        const SessionState(status: StateStatus.success()),
      ).routeName,
      AdminAuthWrapperRoute.name,
    );
  });

  test('opens the auth deep link instead of bare sign-in', () {
    final deepLink = AdminAuthWrapperRoute(
      children: [AdminPasswordSetupRoute(token: 'token')],
    );
    const signedOut = SessionState(status: StateStatus.success());

    expect(
      adminRouteForSessionState(signedOut, authDeepLink: deepLink),
      same(deepLink),
    );
    expect(
      adminRouteForSessionState(
        const SessionState(),
        authDeepLink: deepLink,
      ).routeName,
      SplashRoute.name,
    );
    expect(
      adminRouteForSessionState(
        const SessionState(staff: _admin, status: StateStatus.success()),
        authDeepLink: deepLink,
      ).routeName,
      MainNavigationRoute.name,
    );
  });

  test('picks only an auth-area route as the auth deep link', () {
    final deepLink = AdminAuthWrapperRoute(
      children: [AdminPasswordSetupRoute(token: 'token')],
    );

    expect(adminAuthDeepLink(null), isNull);
    expect(adminAuthDeepLink(const [MainNavigationRoute()]), isNull);
    expect(
      adminAuthDeepLink([const MainNavigationRoute(), deepLink]),
      same(deepLink),
    );
  });

  test('opens the main shell for a signed-in admin', () {
    expect(
      adminRouteForSessionState(
        const SessionState(staff: _admin, status: StateStatus.success()),
      ).routeName,
      MainNavigationRoute.name,
    );
  });
}

const _admin = StaffMember(
  userId: 'staff-admin',
  email: 'admin@kezin.test',
  displayName: 'Admin',
  role: StaffRole.admin,
  isEmergency: false,
);
