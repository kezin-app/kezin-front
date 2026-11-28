import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_app/src/common/config/router/admin_app_router.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  late AdminAppRouter router;

  setUp(() => router = AdminAppRouter());
  tearDown(() => router.dispose());

  final cases = <String, String>{
    '/sign-in': AdminSignInRoute.name,
    '/sign-in/password-setup?token=abc': AdminPasswordSetupRoute.name,
    AdminAppNavigationPaths.home: AdminHomeRoute.name,
    AdminAppNavigationPaths.section(AdminSection.moderation):
        AdminQueueRoute.name,
    AdminAppNavigationPaths.section(AdminSection.incidents):
        AdminSectionRoute.name,
  };

  for (final MapEntry(key: path, value: routeName) in cases.entries) {
    test('$path resolves to $routeName', () {
      final matches = router.matcher.match(path, includePrefixMatches: true);

      expect(matches, isNotNull);
      expect(matches?.expand((match) => match.flattened).last.name, routeName);
    });
  }
}
