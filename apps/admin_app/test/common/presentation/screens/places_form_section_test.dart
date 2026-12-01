import 'package:admin_app/src/common/config/router/admin_app_navigation_paths.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Finder nameRu() => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is KezinTextField && widget.label == 'Name · RU',
    ),
    matching: find.byType(EditableText),
  );

  testWidgets('Add place opens the form and Back returns to the list', (
    tester,
  ) async {
    await harness.pump(
      tester,
      initialPath: AdminAppNavigationPaths.section(AdminSection.places),
    );
    await harness.signIn(tester, StaffRole.moderator);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Add place'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    expect(find.text('Add a place'), findsOneWidget);

    await tester.tap(find.text('Back to places'));
    await ShellHarness.settle(tester);
    expect(find.text('Add a place'), findsNothing);
    expect(find.text('Big Almaty Lake'), findsNothing);
    expect(find.text('Большое Алматинское озеро'), findsOneWidget);
  });

  testWidgets('a place opens by its address and Support only reads it', (
    tester,
  ) async {
    await harness.pump(tester, initialPath: '/home/places/place-4');
    await harness.signIn(tester, StaffRole.support);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);

    expect(find.text('Edit place'), findsOneWidget);
    expect(find.text('Weekly hours'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    expect(find.textContaining('can read the catalog'), findsOneWidget);
  });

  testWidgets('what was typed survives the session ending and a sign-in', (
    tester,
  ) async {
    await harness.pump(tester, initialPath: '/home/places/new');
    await harness.signIn(tester, StaffRole.admin);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);

    await tester.enterText(nameRu(), 'Новое место');
    expect(find.text('Новое место'), findsWidgets);

    await harness.emit(
      tester,
      const StaffSessionState(
        status: StateStatus.success(),
        endReason: StaffSessionEndReason.idle,
        shellOwnerId: 'staff-admin',
      ),
    );
    expect(find.byType(KezinPasswordField), findsOneWidget);
    await harness.emit(
      tester,
      StaffSessionState(
        staff: staffOf(StaffRole.admin),
        status: const StateStatus.success(),
      ),
    );

    expect(find.byType(KezinPasswordField), findsNothing);
    expect(
      tester.widget<EditableText>(nameRu()).controller.text,
      'Новое место',
    );
  });
}
