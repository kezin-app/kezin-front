import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_api/admin_api.dart' show AdminApiPackageModule;
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_events/admin_events.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_places/admin_places.dart';
import 'package:admin_test_support/src/admin_fakes_registration.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/admin_users.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart' show GetItHelper;
import 'package:shared/admin_navigation.dart';

class _NoHeadersProvider implements ApiRequestHeadersProvider {
  @override
  Future<Map<String, dynamic>> headers() async => const {};
}

/// The signed-in staff the use cases of the admin modules read through
/// [AdminStaffSessionContract]; a test sets it with
/// [AdminFakeEnvironment.signIn].
class AdminTestStaffSession implements AdminStaffSessionContract {
  AdminCurrentStaff? staff;

  @override
  AdminCurrentStaff? get currentStaff => staff;

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges =>
      const Stream<AdminCurrentStaff?>.empty();
}

/// The id the seeded fakes know for the staff member of [role].
String fakeStaffIdOf(AdminStaffRole role) => switch (role) {
  AdminStaffRole.superAdmin => 'fake-staff-super_admin',
  AdminStaffRole.admin => 'fake-staff-admin',
  AdminStaffRole.moderator => 'fake-staff-moderator',
  AdminStaffRole.support => 'fake-staff-support',
};

/// The staff member of [role] as the seeded fakes know them.
AdminCurrentStaff fakeStaffOf(AdminStaffRole role) => AdminCurrentStaff(
  userId: fakeStaffIdOf(role),
  email: '${role.name}@example.test',
  displayName: 'Staff ${role.name}',
  role: role,
);

/// Every admin module started on the real containers, with the seeded fakes
/// in place of the remote data sources and a staff session the test signs
/// in: the blocs, use cases and repositories a screen resolves are the real
/// ones.
class AdminFakeEnvironment {
  AdminFakeEnvironment._();

  final AdminTestStaffSession session = AdminTestStaffSession();

  /// Starts the modules in the global container. [role] signs that role in
  /// at once; [webPush] replaces the module's gateway,
  /// which reports an unsupported browser off the web.
  static Future<AdminFakeEnvironment> create({
    AdminStaffRole? role,
    StaffWebPushGateway? webPush,
  }) async {
    await sl.reset();
    FakeCallControl.reset();
    final environment = AdminFakeEnvironment._();
    sl.registerSingleton<ApiRequestHeadersProvider>(_NoHeadersProvider());
    final gh = GetItHelper(sl);
    await AdminApiPackageModule().init(gh);
    await AdminAuthPackageModule().init(gh);
    await registerAdminAuthFakes(sl);
    // The modules built after this read the staff of the test (their fake
    // servers check the role), not the session store of admin_auth.
    if (sl.isRegistered<AdminStaffSessionContract>()) {
      await sl.unregister<AdminStaffSessionContract>();
    }
    sl.registerSingleton<AdminStaffSessionContract>(environment.session);
    await AdminEventsPackageModule().init(gh);
    await AdminModerationPackageModule().init(gh);
    await AdminCompliancePackageModule().init(gh);
    await AdminAnalyticsPackageModule().init(gh);
    await AdminUsersPackageModule().init(gh);
    // Off the web the module's own gateway reports an unsupported browser.
    if (webPush != null) {
      await sl.unregister<StaffWebPushGateway>();
      sl.registerSingleton<StaffWebPushGateway>(webPush);
    }
    await AdminPlacesPackageModule().init(gh);
    // The containers register only real data sources; the seeded fakes
    // replace them before anything resolves one.
    await registerAdminEventsFakes(sl);
    await registerAdminModerationFakes(sl);
    await registerAdminComplianceFakes(sl);
    await registerAdminAnalyticsFakes(sl);
    await registerAdminUsersFakes(sl);
    await registerAdminPlacesFakes(sl);
    if (role != null) environment.signIn(role);
    return environment;
  }

  /// Makes the staff member of [role] the signed-in one.
  void signIn(AdminStaffRole role) => session.staff = fakeStaffOf(role);

  /// Nobody is signed in.
  void signOut() => session.staff = null;

  Future<void> dispose() async {
    FakeCallControl.reset();
    await sl.reset();
  }
}
