import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/age_reviews/data/datasources/fake_age_review_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/queue_ui_harness.dart';

const _path = '/home/moderation/age-reviews';
const _list = FakeAgeReviewRemoteDataSource.listOp;
const _decide = FakeAgeReviewRemoteDataSource.decideOp;

Finder _dialogButton(String label) => find.descendant(
  of: find.byType(KezinDialog<bool>),
  matching: find.widgetWithText(KezinButton, label),
);

Future<void> _openDecision(
  WidgetTester tester,
  String buttonLabel, {
  String note = 'Same phone number as the first attempt.',
}) async {
  final button = find.widgetWithText(KezinButton, buttonLabel).first;
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await settleAdmin(tester);
  await tester.enterText(
    find.descendant(
      of: find.byType(KezinDialog<bool>),
      matching: find.byType(EditableText),
    ),
    note,
  );
  await tester.pump();
}

void main() {
  for (final locale in queueUiLocales) {
    final l10n = moderationL10n(locale);
    final lang = locale.languageCode;

    // BRQ-01 A14, AC10; decisions of 202.9: an open review offers both
    // decisions, a decided one offers none and shows who decided and why.
    testWidgets('statuses: open, refused and allowed reviews [$lang]', (
      tester,
    ) async {
      await pumpModerationScreen(
        tester,
        role: AdminStaffRole.moderator,
        path: _path,
        locale: locale,
      );
      // All: three open and one refused.
      expect(find.text(l10n.ageReviewStatusOpen), findsNWidgets(3));
      expect(find.text(l10n.ageReviewStatusRefused), findsWidgets);
      expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(3));
      expect(find.text(l10n.ageReviewAllowRegistration), findsNWidgets(3));
      // The decided review shows its note and nobody's phone or id.
      expect(
        find.textContaining(
          'Same phone number and the same day and month of birth.',
        ),
        findsOneWidget,
      );

      // Refused: the decided one only, no buttons.
      await chooseFilter(
        tester,
        l10n.ageReviewsColumnStatus,
        l10n.ageReviewStatusRefused,
      );
      await settleAdmin(tester);
      expect(find.text(l10n.ageReviewKeepRefusal), findsNothing);
      expect(find.text(l10n.ageReviewAllowRegistration), findsNothing);
      expect(find.text(l10n.ageReviewsEmptyTitle), findsNothing);

      // Allowed: nothing seeded, the empty state.
      await chooseFilter(
        tester,
        l10n.ageReviewsColumnStatus,
        l10n.ageReviewStatusAllowed,
      );
      await settleAdmin(tester);
      expect(find.text(l10n.ageReviewsEmptyTitle), findsOneWidget);
      expect(
        find.text(l10n.ageReviewsEmptyFilteredDescription),
        findsOneWidget,
      );

      // Open: three reviews with both buttons each.
      await chooseFilter(
        tester,
        l10n.ageReviewsColumnStatus,
        l10n.ageReviewStatusOpen,
      );
      await settleAdmin(tester);
      expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(3));
    });
  }

  final l10n = moderationL10n(const Locale('en'));

  testWidgets('first load shows the loading table, then the reviews', (
    tester,
  ) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      beforePump: () => FakeCallControl.instance.hold(_list),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(l10n.ageReviewKeepRefusal), findsNothing);
    expect(find.text(l10n.ageReviewsEmptyTitle), findsNothing);
    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(3));
  });

  testWidgets('a failed first load shows the error with a retry', (
    tester,
  ) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      beforePump: () => FakeCallControl.instance.failNext(_list),
    );
    expect(find.text(l10n.ageReviewsErrorTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, l10n.caseRetry));
    await settleAdmin(tester);
    expect(find.text(l10n.ageReviewsErrorTitle), findsNothing);
    expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(3));
  });

  testWidgets('a 403 shows the not-available state and nothing else', (
    tester,
  ) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.support,
      path: _path,
      beforePump: () =>
          FakeCallControl.instance.failNext(_list, statusCode: 403),
    );
    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.text(l10n.ageReviewsTitle), findsNothing);
  });

  testWidgets('a failed reload keeps the reviews on the screen', (
    tester,
  ) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    FakeCallControl.instance.failNext(_list);
    await tester.tap(find.widgetWithText(KezinButton, l10n.queueRefresh));
    await settleAdmin(tester);
    expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(3));
    expect(find.text(l10n.ageReviewsErrorTitle), findsNothing);
  });

  for (final decision in [
    (label: l10n.ageReviewKeepRefusal, done: l10n.ageReviewDecidedKept),
    (
      label: l10n.ageReviewAllowRegistration,
      done: l10n.ageReviewDecidedAllowed,
    ),
  ]) {
    testWidgets('"${decision.label}": loading on its button, success', (
      tester,
    ) async {
      await pumpModerationScreen(
        tester,
        role: AdminStaffRole.moderator,
        path: _path,
      );
      await _openDecision(tester, decision.label);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(decision.label),
        operation: _decide,
      );
      // The dialog closed, one review fewer is open, a snackbar says why.
      expect(find.byType(KezinDialog<bool>), findsNothing);
      expect(find.text(decision.done), findsOneWidget);
      expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(2));
    });

    testWidgets('"${decision.label}": loading on its button, failure', (
      tester,
    ) async {
      await pumpModerationScreen(
        tester,
        role: AdminStaffRole.moderator,
        path: _path,
      );
      await _openDecision(tester, decision.label);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(decision.label),
        operation: _decide,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      // The dialog stays with the error; nothing changed behind it.
      expect(find.text(l10n.ageReviewErrorTitle), findsOneWidget);
      expect(find.byType(KezinDialog<bool>), findsOneWidget);
    });

    testWidgets('"${decision.label}": a short note is refused, cancel '
        'changes nothing', (tester) async {
      await pumpModerationScreen(
        tester,
        role: AdminStaffRole.admin,
        path: _path,
      );
      await _openDecision(tester, decision.label, note: 'no');
      await tester.tap(_dialogButton(decision.label));
      await settleAdmin(tester);
      expect(find.text(l10n.ageReviewNoteError), findsOneWidget);
      expect(FakeCallControl.instance.calls(_decide), 0);
      await tester.tap(_dialogButton(l10n.caseActionCancel));
      await settleAdmin(tester);
      expect(find.byType(KezinDialog<bool>), findsNothing);
      expect(FakeCallControl.instance.calls(_decide), 0);
      expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(3));
    });
  }

  testWidgets('a review decided meanwhile closes the dialog, reloads and '
      'says so', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    await _openDecision(tester, l10n.ageReviewKeepRefusal);
    FakeCallControl.instance.failNext(
      _decide,
      statusCode: 409,
      errorCode: 'ADMIN_AGE_REVIEW_ALREADY_DECIDED',
    );
    await tester.tap(_dialogButton(l10n.ageReviewKeepRefusal));
    await settleAdmin(tester);
    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(find.text(l10n.ageReviewErrorAlreadyDecided), findsOneWidget);
  });

  testWidgets('"Refresh": loading on its button, success', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, l10n.queueRefresh),
      operation: _list,
    );
  });

  testWidgets('"Refresh": loading on its button, failure', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, l10n.queueRefresh),
      operation: _list,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
  });

  testWidgets('the page meets WCAG 2.2 AA', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    await expectMeetsWcagAa(tester);
  });
}
