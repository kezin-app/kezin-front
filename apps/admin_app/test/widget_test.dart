import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/navigation/admin_root_route_resolver.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('keeps recoverable session failures away from auth', () {
    const failure = UnknownFailure(source: 'test');

    expect(
      adminRoutesForSessionState(const StaffSessionState()).single.routeName,
      SplashRoute.name,
    );
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(status: StateStatus.loading()),
      ).single.routeName,
      SplashRoute.name,
    );
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(status: StateStatus.error(failure)),
      ).single.routeName,
      SplashRoute.name,
    );
  });

  test('opens auth only for a confirmed empty session', () {
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(status: StateStatus.success()),
      ).single.routeName,
      AdminAuthWrapperRoute.name,
    );
  });

  test('opens the auth deep link instead of bare sign-in', () {
    final deepLink = AdminAuthWrapperRoute(
      children: [AdminPasswordSetupRoute(token: 'token')],
    );
    const signedOut = StaffSessionState(status: StateStatus.success());

    expect(
      adminRoutesForSessionState(signedOut, authDeepLink: deepLink).single,
      same(deepLink),
    );
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(),
        authDeepLink: deepLink,
      ).single.routeName,
      SplashRoute.name,
    );
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(staff: _admin, status: StateStatus.success()),
        authDeepLink: deepLink,
      ).single.routeName,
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

  test('keeps the shell under sign-in after the server ended it', () {
    const ended = StaffSessionState(
      status: StateStatus.success(),
      endReason: StaffSessionEndReason.idle,
      shellOwnerId: 'staff-admin',
    );

    expect(adminRoutesForSessionState(ended).map((route) => route.routeName), [
      MainNavigationRoute.name,
      AdminAuthWrapperRoute.name,
    ]);
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(
          status: StateStatus.loading(),
          shellOwnerId: 'staff-admin',
        ),
      ).map((route) => route.routeName),
      [MainNavigationRoute.name, AdminAuthWrapperRoute.name],
    );
  });

  test('an ended session without a shell opens sign-in only', () {
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(
          status: StateStatus.success(),
          endReason: StaffSessionEndReason.revoked,
        ),
      ).single.routeName,
      AdminAuthWrapperRoute.name,
    );
  });

  test('opens the section address after sign-in', () {
    const deepLink = MainNavigationRoute(children: [AdminNotFoundRoute()]);
    const signedIn = StaffSessionState(
      staff: _admin,
      status: StateStatus.success(),
    );

    expect(
      adminRoutesForSessionState(signedIn, mainDeepLink: deepLink).single,
      same(deepLink),
    );
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(status: StateStatus.success()),
        mainDeepLink: deepLink,
      ).single.routeName,
      AdminAuthWrapperRoute.name,
    );
    expect(adminMainDeepLink(null), isNull);
    expect(adminMainDeepLink([const AdminAuthWrapperRoute()]), isNull);
    expect(adminMainDeepLink([deepLink]), same(deepLink));
  });

  test('opens the main shell for a signed-in admin', () {
    expect(
      adminRoutesForSessionState(
        const StaffSessionState(staff: _admin, status: StateStatus.success()),
      ).single.routeName,
      MainNavigationRoute.name,
    );
  });
}

const _admin = StaffMember(
  userId: 'staff-admin',
  email: 'admin@kezin.test',
  displayName: 'Admin',
  role: AdminStaffRole.admin,
  isEmergency: false,
);
