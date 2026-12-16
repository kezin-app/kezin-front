import 'package:admin_auth/admin_auth.dart';
import 'package:brand/brand_config.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/shell_harness.dart';

/// Every screen names the browser tab, with no personal data (BRQ-13 R17).
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Future<void> wait(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  Future<void> open(WidgetTester tester, String address) async {
    harness.pathOpener.open(address);
    await wait(tester);
  }

  Future<void> start(WidgetTester tester, String address) async {
    await harness.pump(tester, initialPath: address);
    await harness.signIn(tester, AdminStaffRole.superAdmin);
    await wait(tester);
  }

  String title() => harness.documentTitle.title;

  testWidgets('a case is named by its number and the tab follows the screen', (
    tester,
  ) async {
    await start(tester, AdminModerationPaths.caseOf('case-C-2026-0412'));
    expect(title(), 'Case C-2026-0412 · ${BrandConfig.appName} Admin');

    await tester.tap(find.text('Places'));
    await wait(tester);
    expect(title(), 'Places · ${BrandConfig.appName} Admin');

    await tester.tap(find.text('Moderation'));
    await wait(tester);
    expect(title(), 'Case C-2026-0412 · ${BrandConfig.appName} Admin');
  });

  testWidgets('an event is named by its id, not its title', (tester) async {
    await start(tester, sectionPath(AdminSection.users));

    await open(
      tester,
      AdminEventsPaths.eventOf(
        '00000000-0000-4000-8000-000000000004',
        caseId: 'case-1',
      ),
    );
    expect(title(), 'Event 00000000 · ${BrandConfig.appName} Admin');
  });

  testWidgets('not found and sign-in have their own names', (tester) async {
    await start(tester, '/home/nothing-here');
    expect(title(), 'Page not found · ${BrandConfig.appName} Admin');

    await harness.emit(
      tester,
      const StaffSessionState(status: StateStatus.success()),
    );
    await wait(tester);
    expect(title(), 'Sign in · ${BrandConfig.appName} Admin');
  });
}
