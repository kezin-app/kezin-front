import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  for (final role in StaffRole.values) {
    testWidgets('${role.name} opens the place catalog from the sidebar', (
      tester,
    ) async {
      await harness.pump(
        tester,
        initialPath: AdminAppNavigationPaths.section(AdminSection.places),
      );
      await harness.signIn(tester, role);
      // The seeded fake answers after a short delay.
      await tester.pump(const Duration(seconds: 1));
      await ShellHarness.settle(tester);
      expect(find.text('Big Almaty Lake'), findsNothing);
      expect(find.text('Большое Алматинское озеро'), findsOneWidget);
      expect(find.text('Not confirmed for 90 days'), findsWidgets);
      expect(find.text('Section is coming soon'), findsNothing);
      // Support reads the catalog; the other roles also archive and restore.
      expect(
        find.text('Archive'),
        role == StaffRole.support ? findsNothing : findsWidgets,
      );
    });
  }
}
