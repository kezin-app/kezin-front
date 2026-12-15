import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';
import '../../support/shell_harness.dart';

/// Unsaved input is not left unasked (BRQ-13 R16).
void main() {
  usePackageAssets();

  const discardTitle = 'Discard unsaved changes?';
  const switchTitle = 'Leave unsaved changes?';

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Finder nameRu() => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is KezinTextField && widget.label == 'Name · RU',
    ),
    matching: find.byType(EditableText),
  );

  Future<void> wait(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await ShellHarness.settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await ShellHarness.settle(tester);
    await tester.tap(finder);
    await wait(tester);
  }

  /// Back of the page header, with the form scrolled to its top.
  Future<void> back(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await ShellHarness.settle(tester);
    final scroll = tester.state<ScrollableState>(
      find
          .ancestor(
            of: find.text('Back to places'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    scroll.position.jumpTo(0);
    await ShellHarness.settle(tester);
    await tester.tap(find.text('Back to places'));
    await wait(tester);
  }

  /// The new-place form, opened from the list.
  Future<void> openForm(WidgetTester tester) async {
    await harness.pump(tester, initialPath: sectionPath(AdminSection.places));
    await harness.signIn(tester, AdminStaffRole.moderator);
    await wait(tester);
    await tap(tester, find.widgetWithText(KezinButton, 'Add place'));
  }

  testWidgets('Back leaves a form with no changes without a question', (
    tester,
  ) async {
    await openForm(tester);

    await back(tester);

    expect(find.text(discardTitle), findsNothing);
    expect(find.text('Add a place'), findsNothing);
  });

  testWidgets('Back asks first and Keep editing keeps what was typed', (
    tester,
  ) async {
    await openForm(tester);
    await tester.enterText(nameRu(), 'Новое место');

    await back(tester);
    expect(find.text(discardTitle), findsOneWidget);
    await tap(tester, find.widgetWithText(KezinButton, 'Keep editing'));

    expect(find.text('Add a place'), findsOneWidget);
    expect(find.text('Новое место'), findsOneWidget);

    await back(tester);
    await tap(tester, find.widgetWithText(KezinButton, 'Discard changes'));

    expect(find.text('Add a place'), findsNothing);
    expect(harness.unsaved.hasUnsaved, isFalse);
  });

  testWidgets('switching the section asks and keeps the draft', (tester) async {
    await openForm(tester);
    await tester.enterText(nameRu(), 'Новое место');

    await tap(tester, find.text('Users'));
    expect(find.text(switchTitle), findsOneWidget);
    await tap(tester, find.widgetWithText(KezinButton, 'Keep editing'));
    expect(find.text('Add a place'), findsOneWidget);

    await tap(tester, find.text('Users'));
    await tap(tester, find.widgetWithText(KezinButton, 'Switch section'));
    expect(find.text('Add a place'), findsNothing);

    // The draft is hidden now, so other sections are not held up by it.
    await tap(tester, find.text('Compliance'));
    expect(find.text(switchTitle), findsNothing);

    await tap(tester, find.text('Places'));
    expect(find.text('Новое место'), findsOneWidget);
  });

  testWidgets('the section shown asks before going to its first screen', (
    tester,
  ) async {
    await openForm(tester);
    await tester.enterText(nameRu(), 'Новое место');

    await tap(tester, find.text('Places'));
    expect(find.text(discardTitle), findsOneWidget);
    await tap(tester, find.widgetWithText(KezinButton, 'Keep editing'));
    expect(find.text('Новое место'), findsOneWidget);

    await tap(tester, find.text('Places'));
    await tap(tester, find.widgetWithText(KezinButton, 'Discard changes'));
    expect(find.text('Add a place'), findsNothing);
  });

  testWidgets('a dialog form asks on close, Cancel and Escape', (tester) async {
    await harness.pump(tester, initialPath: '/home/moderation/stop-words');
    await harness.signIn(tester, AdminStaffRole.admin);
    await wait(tester);

    await tap(tester, find.widgetWithText(KezinButton, 'Add a term'));
    await tap(tester, find.widgetWithText(KezinButton, 'Cancel'));
    expect(find.text(discardTitle), findsNothing);
    expect(find.byType(KezinTextField), findsNothing);

    await tap(tester, find.widgetWithText(KezinButton, 'Add a term'));
    await tester.enterText(find.byType(EditableText).last, 'слово');
    await tap(tester, find.widgetWithText(KezinButton, 'Cancel'));
    expect(find.text(discardTitle), findsOneWidget);
    await tap(tester, find.widgetWithText(KezinButton, 'Keep editing'));
    expect(find.text('слово'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Close'));
    expect(find.text(discardTitle), findsOneWidget);
    await tap(tester, find.widgetWithText(KezinButton, 'Keep editing'));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester);
    expect(find.text(discardTitle), findsOneWidget);
    await tap(tester, find.widgetWithText(KezinButton, 'Discard changes'));
    expect(find.text('слово'), findsNothing);
  });

  testWidgets('signing out says that unsaved changes are lost', (tester) async {
    await openForm(tester);
    await tester.enterText(nameRu(), 'Новое место');

    await tap(tester, find.text('Staff moderator'));
    await tap(tester, find.text('Sign out'));

    expect(
      find.text('You have unsaved changes and signing out discards them.'),
      findsOneWidget,
    );
  });
}
