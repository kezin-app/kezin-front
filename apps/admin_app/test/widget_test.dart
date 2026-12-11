import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_app/src/common/presentation/navigation/admin_root_routes.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_places/admin_places.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  const initial = StaffSessionState();
  const checking = StaffSessionState(status: StateStatus.loading());
  const failed = StaffSessionState(
    status: StateStatus.error(UnknownFailure(source: 'test')),
  );
  const signedOut = StaffSessionState(status: StateStatus.success());
  const signedIn = StaffSessionState(
    staff: _admin,
    status: StateStatus.success(),
  );
  // The server ended the session of a staff member whose shell is open.
  const ended = StaffSessionState(
    status: StateStatus.success(),
    endReason: StaffSessionEndReason.idle,
    shellOwnerId: 'staff-admin',
  );
  const signingInAgain = StaffSessionState(
    status: StateStatus.loading(),
    endReason: StaffSessionEndReason.idle,
    shellOwnerId: 'staff-admin',
  );

  final setupLink = AdminAuthWrapperRoute(
    children: [AdminPasswordSetupRoute(token: 'token')],
  );
  final sectionAddress = MainNavigationRoute(
    children: [PageRouteInfo(adminPlacesRoutes.single.name)],
  );

  List<String> names(List<PageRouteInfo> routes) => [
    for (final route in routes) route.routeName,
  ];

  test('keeps recoverable session failures away from auth', () {
    for (final state in [initial, checking, failed]) {
      expect(names(AdminRootRoutes().update(state)), [SplashRoute.name]);
    }
  });

  test('opens auth only for a confirmed empty session', () {
    expect(names(AdminRootRoutes().update(signedOut)), [
      AdminAuthWrapperRoute.name,
    ]);
  });

  test('opens the main shell for a signed-in admin', () {
    expect(names(AdminRootRoutes().update(signedIn)), [
      MainNavigationRoute.name,
    ]);
  });

  test('picks each address by its area', () {
    final opened = [const SplashRoute(), sectionAddress, setupLink];

    expect(
      AdminRootRoutes(opened).update(signedOut).single,
      same(setupLink),
    );
    expect(
      AdminRootRoutes(opened).update(signedIn).single,
      same(sectionAddress),
    );
    // An address of the other area is never opened.
    expect(
      AdminRootRoutes([sectionAddress]).update(signedOut).single,
      const AdminAuthWrapperRoute(),
    );
    expect(
      AdminRootRoutes([setupLink]).update(signedIn).single,
      const MainNavigationRoute(),
    );
  });

  group('the setup link', () {
    test('opens the auth deep link instead of bare sign-in', () {
      final routes = AdminRootRoutes([setupLink]);

      expect(names(routes.update(initial)), [SplashRoute.name]);
      expect(names(routes.update(checking)), [SplashRoute.name]);
      expect(routes.update(signedOut).single, same(setupLink));
    });

    test('waits for a session check that failed at first', () {
      final routes = AdminRootRoutes([setupLink])
        ..update(initial)
        ..update(checking)
        ..update(failed)
        ..update(checking);

      expect(routes.update(signedOut).single, same(setupLink));
    });

    test('is dropped after a sign-in', () {
      final routes = AdminRootRoutes([setupLink])..update(signedOut);

      expect(names(routes.update(signedIn)), [MainNavigationRoute.name]);
      expect(routes.update(signedOut).single, const AdminAuthWrapperRoute());
    });

    test('is dropped when a staff member was signed in already', () {
      final routes = AdminRootRoutes([setupLink])..update(signedIn);

      expect(routes.update(signedOut).single, const AdminAuthWrapperRoute());
    });

    test('is dropped after a re-check', () {
      for (final recheck in [checking, failed]) {
        final routes = AdminRootRoutes([setupLink])
          ..update(signedOut)
          ..update(recheck);

        expect(routes.update(signedOut).single, const AdminAuthWrapperRoute());
      }
    });
  });

  group('a section address', () {
    test('opens the section address after sign-in', () {
      // The check finds a running session. When it finds none, the state is
      // the same as after a sign-out, and the address is dropped.
      final routes = AdminRootRoutes([sectionAddress]);

      expect(names(routes.update(initial)), [SplashRoute.name]);
      expect(names(routes.update(checking)), [SplashRoute.name]);
      expect(routes.update(signedIn).single, same(sectionAddress));
    });

    test('is dropped by a sign-out', () {
      final routes = AdminRootRoutes([sectionAddress])..update(signedIn);

      expect(names(routes.update(signedOut)), [AdminAuthWrapperRoute.name]);
      expect(routes.update(signedIn).single, const MainNavigationRoute());
    });

    test('is kept while the shell waits under sign-in', () {
      final routes = AdminRootRoutes([sectionAddress])..update(signedIn);

      for (final state in [ended, signingInAgain, ended]) {
        final shown = routes.update(state);
        expect(names(shown), [
          MainNavigationRoute.name,
          AdminAuthWrapperRoute.name,
        ]);
        expect(shown.first, same(sectionAddress));
      }
      expect(routes.update(signedIn).single, same(sectionAddress));
    });
  });

  test('keeps the shell under sign-in after the server ended it', () {
    final routes = AdminRootRoutes()..update(signedIn);

    for (final state in [ended, signingInAgain]) {
      expect(names(routes.update(state)), [
        MainNavigationRoute.name,
        AdminAuthWrapperRoute.name,
      ]);
    }
  });

  test('an ended session without a shell opens sign-in only', () {
    const endedBeforeShell = StaffSessionState(
      status: StateStatus.success(),
      endReason: StaffSessionEndReason.revoked,
    );

    expect(names(AdminRootRoutes().update(endedBeforeShell)), [
      AdminAuthWrapperRoute.name,
    ]);
  });

  test('an unchanged state gives the same route instances', () {
    for (final state in [
      initial,
      checking,
      failed,
      signedOut,
      signedIn,
      ended,
    ]) {
      for (final opened in [
        const <PageRouteInfo>[],
        [setupLink, sectionAddress],
      ]) {
        final routes = AdminRootRoutes(opened);
        final first = routes.update(state);
        final second = routes.update(state);

        expect(second, hasLength(first.length));
        for (final (index, route) in second.indexed) {
          expect(route, same(first[index]), reason: '$state');
        }
      }
    }
  });
}

const _admin = StaffMember(
  userId: 'staff-admin',
  email: 'admin@kezin.test',
  displayName: 'Admin',
  role: AdminStaffRole.admin,
  isEmergency: false,
);
