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
    testWidgets('${role.name} opens the event lookup from the sidebar', (
      tester,
    ) async {
      await harness.pump(
        tester,
        initialPath: AdminAppNavigationPaths.section(AdminSection.events),
      );
      await harness.signIn(tester, role);
      // The seeded fake answers after a short delay.
      await tester.pump(const Duration(seconds: 1));
      await ShellHarness.settle(tester);
      expect(find.text('Events'), findsWidgets);
      expect(find.text('Board games at the cafe'), findsOneWidget);
      expect(find.text('Section is coming soon'), findsNothing);
    });
  }

  testWidgets('a case link opens the card of an event with its case', (
    tester,
  ) async {
    await harness.pump(
      tester,
      initialPath: AdminAppNavigationPaths.section(AdminSection.moderation),
    );
    await harness.signIn(tester, StaffRole.moderator);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);

    harness.registry.open(
      const AdminEventRouteContract(
        eventId: '00000000-0000-4000-8000-000000000004',
        caseId: 'case-1',
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);

    expect(find.text('Language exchange evening'), findsWidgets);
    expect(find.text('Review routing'), findsOneWidget);
  });
}
