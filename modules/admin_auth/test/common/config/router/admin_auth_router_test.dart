import 'package:admin_auth/src/common/config/constants/admin_auth_navigation_paths.dart';
import 'package:admin_auth/src/common/config/router/admin_auth_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('declares sign-in as the module root route', () {
    final route = adminAuthRoutes.single;

    expect(route.path, AdminAuthNavigationPaths.signIn);
    expect(route.page.name, AdminAuthWrapperRoute.name);
  });

  test('declares the sign-in form and password setup as child routes', () {
    final children = adminAuthRoutes.single.children;

    expect(children, isNotNull);
    expect(children, hasLength(2));
    expect(children?.first.path, AdminAuthNavigationPaths.signInForm);
    expect(children?.first.page.name, AdminSignInRoute.name);
    expect(children?.last.path, AdminAuthNavigationPaths.passwordSetup);
    expect(children?.last.page.name, AdminPasswordSetupRoute.name);
  });
}
