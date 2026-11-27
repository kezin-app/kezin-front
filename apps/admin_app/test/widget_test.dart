import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/navigation/admin_root_route_resolver.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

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

  test('opens the main shell for a signed-in admin', () {
    expect(
      adminRouteForSessionState(
        SessionState(user: _admin, status: const StateStatus.success()),
      ).routeName,
      MainNavigationRoute.name,
    );
  });
}

final _admin = User(
  id: 'admin-1',
  email: 'admin@example.com',
  role: UserRole.admin,
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
  isUserDataUploaded: true,
);
