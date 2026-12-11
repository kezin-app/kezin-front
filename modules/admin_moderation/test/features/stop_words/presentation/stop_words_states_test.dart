import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/stop_words/data/datasources/fake_stop_word_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/queue_ui_harness.dart';

const _path = '/home/moderation/stop-words';
const _list = FakeStopWordRemoteDataSource.listOp;
const _create = FakeStopWordRemoteDataSource.createOp;
const _update = FakeStopWordRemoteDataSource.updateOp;
const _archive = FakeStopWordRemoteDataSource.archiveOp;

final _l10n = moderationL10n(const Locale('en'));

Finder _dialog() => find.byType(KezinDialog<bool>);

Finder _dialogButton(String label) => find.descendant(
  of: _dialog(),
  matching: find.widgetWithText(KezinButton, label),
);

Finder _dialogField(int index) => find
    .descendant(of: _dialog(), matching: find.byType(EditableText))
    .at(index);

Future<void> _tapRowButton(
  WidgetTester tester,
  String label, {
  int row = 0,
}) async {
  final button = find.widgetWithText(KezinButton, label).at(row);
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await settleAdmin(tester);
}

Future<void> _openAdd(WidgetTester tester, {String term = 'new term'}) async {
  await tester.tap(find.widgetWithText(KezinButton, _l10n.stopWordsAdd));
  await settleAdmin(tester);
  await tester.enterText(_dialogField(0), term);
  await tester.pump();
}

Future<void> _openEdit(WidgetTester tester, {String term = 'changed'}) async {
  await _tapRowButton(tester, _l10n.stopWordEdit);
  await tester.enterText(_dialogField(0), term);
  await tester.pump();
}

Future<void> _openRemove(
  WidgetTester tester, {
  String reason = 'A legitimate text matched.',
}) async {
  await _tapRowButton(tester, _l10n.stopWordRemove);
  await tester.enterText(_dialogField(0), reason);
  await tester.pump();
}

Future<void> _pump(
  WidgetTester tester, {
  AdminStaffRole role = AdminStaffRole.moderator,
  void Function()? beforePump,
  bool settle = true,
}) => pumpModerationScreen(
  tester,
  role: role,
  path: _path,
  size: adminWideContentSize,
  beforePump: beforePump,
  settle: settle,
);

void main() {
  for (final locale in queueUiLocales) {
    final l10n = moderationL10n(locale);
    // BRQ-04 S5 step 4: the list shows the term, its language and its
    // severity; the filters narrow it.
    testWidgets('statuses: languages and severities filter the list '
        '[${locale.languageCode}]', (tester) async {
      await pumpModerationScreen(
        tester,
        role: AdminStaffRole.admin,
        path: _path,
        size: adminWideContentSize,
        locale: locale,
      );
      final edits = find.widgetWithText(KezinButton, l10n.stopWordEdit);
      expect(edits, findsNWidgets(8));
      await chooseFilter(
        tester,
        l10n.stopWordsColumnLanguage,
        l10n.stopWordLanguageKk,
      );
      expect(edits, findsNWidgets(2));
      await chooseFilter(
        tester,
        l10n.stopWordsColumnLanguage,
        l10n.stopWordLanguageRu,
      );
      expect(edits, findsNWidgets(3));
      await chooseFilter(
        tester,
        l10n.stopWordsColumnLanguage,
        l10n.stopWordLanguageEn,
      );
      expect(edits, findsNWidgets(3));
      // Ambiguous only: no row says "clear" any more.
      await chooseFilter(
        tester,
        l10n.stopWordsColumnSeverity,
        l10n.stopWordSeverityAmbiguous,
      );
      expect(find.text(l10n.stopWordSeverityClear), findsNothing);
      expect(find.text(l10n.stopWordSeverityAmbiguous), findsWidgets);
    });
  }

  testWidgets('first load shows the loading table, then the terms', (
    tester,
  ) async {
    await _pump(
      tester,
      beforePump: () => FakeCallControl.instance.hold(_list),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.widgetWithText(KezinButton, _l10n.stopWordEdit), findsNothing);
    expect(find.text(_l10n.stopWordsEmptyTitle), findsNothing);
    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(
      find.widgetWithText(KezinButton, _l10n.stopWordEdit),
      findsNWidgets(8),
    );
  });

  testWidgets('a failed first load shows the error with a retry', (
    tester,
  ) async {
    await _pump(
      tester,
      beforePump: () => FakeCallControl.instance.failNext(_list),
    );
    expect(find.text(_l10n.stopWordsErrorTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, _l10n.caseRetry));
    await settleAdmin(tester);
    expect(find.text(_l10n.stopWordsErrorTitle), findsNothing);
    expect(
      find.widgetWithText(KezinButton, _l10n.stopWordEdit),
      findsNWidgets(8),
    );
  });

  testWidgets('a 403 shows the not-available state and nothing else', (
    tester,
  ) async {
    await _pump(
      tester,
      role: AdminStaffRole.support,
      beforePump: () =>
          FakeCallControl.instance.failNext(_list, statusCode: 403),
    );
    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.text(_l10n.stopWordsTitle), findsNothing);
  });

  testWidgets('a failed reload keeps the terms on the screen', (tester) async {
    await _pump(tester);
    FakeCallControl.instance.failNext(_list);
    await tester.tap(find.widgetWithText(KezinButton, _l10n.queueRefresh));
    await settleAdmin(tester);
    expect(
      find.widgetWithText(KezinButton, _l10n.stopWordEdit),
      findsNWidgets(8),
    );
    expect(find.text(_l10n.stopWordsErrorTitle), findsNothing);
  });

  testWidgets('the sortable headers ask the server again', (tester) async {
    await _pump(tester);
    final before = FakeCallControl.instance.calls(_list);
    await tester.tap(find.text(_l10n.stopWordsColumnAdded));
    await settleAdmin(tester);
    expect(FakeCallControl.instance.calls(_list), before + 1);
  });

  group('add', () {
    testWidgets('loading on the Add button, success', (tester) async {
      await _pump(tester);
      await _openAdd(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(_l10n.stopWordAddSubmit),
        operation: _create,
      );
      expect(_dialog(), findsNothing);
      expect(find.text(_l10n.stopWordAdded), findsOneWidget);
      expect(
        find.widgetWithText(KezinButton, _l10n.stopWordEdit),
        findsNWidgets(9),
      );
    });

    testWidgets('loading on the Add button, failure', (tester) async {
      await _pump(tester);
      await _openAdd(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(_l10n.stopWordAddSubmit),
        operation: _create,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(_l10n.stopWordErrorTitle), findsOneWidget);
      expect(_dialog(), findsOneWidget);
    });

    testWidgets('an empty term is refused before any request; cancel '
        'changes nothing', (tester) async {
      await _pump(tester);
      await _openAdd(tester, term: '');
      await tester.tap(_dialogButton(_l10n.stopWordAddSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.stopWordTermError), findsOneWidget);
      expect(FakeCallControl.instance.calls(_create), 0);
      await tester.tap(_dialogButton(_l10n.caseActionCancel));
      await settleAdmin(tester);
      expect(_dialog(), findsNothing);
      expect(FakeCallControl.instance.calls(_create), 0);
      expect(
        find.widgetWithText(KezinButton, _l10n.stopWordEdit),
        findsNWidgets(8),
      );
    });

    testWidgets('a duplicate stays in the dialog with its message', (
      tester,
    ) async {
      await _pump(tester);
      // The dialog opens on Russian; the seeded Russian term, any case.
      await _openAdd(tester, term: 'ЭСКОРТ');
      await tester.tap(_dialogButton(_l10n.stopWordAddSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.stopWordErrorDuplicate), findsOneWidget);
      expect(_dialog(), findsOneWidget);
    });
  });

  group('edit', () {
    testWidgets('loading on the Save button, success', (tester) async {
      await _pump(tester);
      await _openEdit(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(_l10n.stopWordEditSubmit),
        operation: _update,
      );
      expect(_dialog(), findsNothing);
      expect(find.text(_l10n.stopWordSaved), findsOneWidget);
    });

    testWidgets('loading on the Save button, failure', (tester) async {
      await _pump(tester);
      await _openEdit(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(_l10n.stopWordEditSubmit),
        operation: _update,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(_l10n.stopWordErrorTitle), findsOneWidget);
      expect(_dialog(), findsOneWidget);
    });

    testWidgets('saving with nothing changed is refused with no request', (
      tester,
    ) async {
      await _pump(tester);
      await _tapRowButton(tester, _l10n.stopWordEdit);
      await tester.tap(_dialogButton(_l10n.stopWordEditSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.stopWordEditUnchanged), findsOneWidget);
      expect(FakeCallControl.instance.calls(_update), 0);
      await tester.tap(_dialogButton(_l10n.caseActionCancel));
      await settleAdmin(tester);
      expect(_dialog(), findsNothing);
      expect(FakeCallControl.instance.calls(_update), 0);
    });

    testWidgets('a term removed meanwhile closes the dialog and says so', (
      tester,
    ) async {
      await _pump(tester);
      await _openEdit(tester);
      FakeCallControl.instance.failNext(
        _update,
        statusCode: 404,
        errorCode: 'ADMIN_REPORT_STOP_WORD_NOT_FOUND',
      );
      await tester.tap(_dialogButton(_l10n.stopWordEditSubmit));
      await settleAdmin(tester);
      expect(_dialog(), findsNothing);
      expect(find.text(_l10n.stopWordErrorNotFound), findsOneWidget);
    });
  });

  group('remove', () {
    testWidgets('loading on the Remove button, success', (tester) async {
      await _pump(tester);
      await _openRemove(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(_l10n.stopWordRemoveSubmit),
        operation: _archive,
      );
      expect(_dialog(), findsNothing);
      expect(find.text(_l10n.stopWordRemoved), findsOneWidget);
      expect(
        find.widgetWithText(KezinButton, _l10n.stopWordEdit),
        findsNWidgets(7),
      );
    });

    testWidgets('loading on the Remove button, failure', (tester) async {
      await _pump(tester);
      await _openRemove(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: _dialogButton(_l10n.stopWordRemoveSubmit),
        operation: _archive,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(_l10n.stopWordErrorTitle), findsOneWidget);
      expect(_dialog(), findsOneWidget);
    });

    testWidgets('a short reason is refused; cancel removes nothing', (
      tester,
    ) async {
      await _pump(tester);
      await _openRemove(tester, reason: 'no');
      await tester.tap(_dialogButton(_l10n.stopWordRemoveSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.stopWordReasonError), findsOneWidget);
      expect(FakeCallControl.instance.calls(_archive), 0);
      await tester.tap(_dialogButton(_l10n.caseActionCancel));
      await settleAdmin(tester);
      expect(_dialog(), findsNothing);
      expect(FakeCallControl.instance.calls(_archive), 0);
      expect(
        find.widgetWithText(KezinButton, _l10n.stopWordEdit),
        findsNWidgets(8),
      );
    });

    testWidgets('offers no edit or delete of the removal afterwards (R6)', (
      tester,
    ) async {
      await _pump(tester);
      await _openRemove(tester);
      await tester.tap(_dialogButton(_l10n.stopWordRemoveSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.stopWordRemoved), findsOneWidget);
      // Removed terms leave the list: nothing to edit or delete again.
      expect(
        find.widgetWithText(KezinButton, _l10n.stopWordRemove),
        findsNWidgets(7),
      );
    });
  });

  testWidgets('"Refresh": loading on its button, success', (tester) async {
    await _pump(tester);
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, _l10n.queueRefresh),
      operation: _list,
    );
  });

  testWidgets('"Refresh": loading on its button, failure', (tester) async {
    await _pump(tester);
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, _l10n.queueRefresh),
      operation: _list,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
  });

  testWidgets('the page meets WCAG 2.2 AA', (tester) async {
    await _pump(tester, role: AdminStaffRole.admin);
    await expectMeetsWcagAa(tester);
  });
}
