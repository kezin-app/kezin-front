import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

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

  /// Fills the new-place form with a nature place and saves it.
  Future<void> addPlace(WidgetTester tester) async {
    Finder field(String label) => find.descendant(
      of: find.byWidgetPredicate(
        (widget) =>
            (widget is KezinTextField && widget.label == label) ||
            (widget is KezinTextArea && widget.label == label),
      ),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field('Name · RU'), 'Аааа новое место');
    await tester.enterText(field('Name · KK'), 'Аааа жаңа орын');
    await tester.enterText(field('Name · EN'), 'Aaaa new place');
    await tester.enterText(field('Entry · RU'), 'Вход свободный');
    await tester.ensureVisible(find.text('Choose on the map'));
    await tester.pump();
    await tester.tap(find.text('Choose on the map'));
    await ShellHarness.settle(tester);
    await tester.enterText(field('Name or address'), 'ko');
    await ShellHarness.settle(tester);
    await tester.tap(find.byType(KezinLocationCard).first);
    await ShellHarness.settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Choose this place'));
    await ShellHarness.settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Save'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  testWidgets('Add place opens the form and Back returns to the list', (
    tester,
  ) async {
    await harness.pump(
      tester,
      initialPath: sectionPath(AdminSection.places),
    );
    await harness.signIn(tester, AdminStaffRole.moderator);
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

  testWidgets('a place added from the list shows up without a Refresh', (
    tester,
  ) async {
    await harness.pump(tester, initialPath: sectionPath(AdminSection.places));
    await harness.signIn(tester, AdminStaffRole.moderator);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Add place'));
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);

    await addPlace(tester);

    // Saved input is left without a question.
    expect(find.text('Discard unsaved changes?'), findsNothing);
    expect(harness.unsaved.hasUnsaved, isFalse);
    expect(find.text('Add a place'), findsNothing);
    expect(find.text('Аааа новое место'), findsOneWidget);
  });

  testWidgets('a place added from the form address shows up in the list', (
    tester,
  ) async {
    await harness.pump(tester, initialPath: '/home/places/new');
    await harness.signIn(tester, AdminStaffRole.admin);
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);

    await addPlace(tester);

    // Saved input is left without a question.
    expect(find.text('Discard unsaved changes?'), findsNothing);
    expect(harness.unsaved.hasUnsaved, isFalse);
    expect(find.text('Add a place'), findsNothing);
    expect(find.text('Аааа новое место'), findsOneWidget);
  });

  testWidgets('a place opens by its address and Support only reads it', (
    tester,
  ) async {
    await harness.pump(tester, initialPath: '/home/places/place-4');
    await harness.signIn(tester, AdminStaffRole.support);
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
    await harness.signIn(tester, AdminStaffRole.admin);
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
        staff: staffOf(AdminStaffRole.admin),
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
