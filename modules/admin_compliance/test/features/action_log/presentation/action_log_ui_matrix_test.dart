import 'package:admin_compliance/src/common/presentation/extensions/log_code_labels_x.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/action_log/data/datasources/fake_action_log_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

const _path = '/home/compliance/action-log';
const _list = FakeActionLogRemoteDataSource.listOp;
const _get = FakeActionLogRemoteDataSource.getOp;

/// BRQ-13 R6, A17, AC6, AC13 and Q-AUDITS-1: the staff action log is read by
/// super admin, admin and moderator; support never opens it. Entries cannot
/// be edited or deleted, so the only actions on the screen are to refresh,
/// to filter and to open an entry.
const _readers = {
  AdminStaffRole.superAdmin,
  AdminStaffRole.admin,
  AdminStaffRole.moderator,
};

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;

    for (final role in AdminStaffRole.values) {
      testWidgets('action log for $role in $code', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );
        final calls = FakeCallControl.instance;

        if (!_readers.contains(role)) {
          expect(find.byType(AdminNotAvailableState), findsOneWidget);
          expect(find.byType(KezinTable<ActionLogEntry>), findsNothing);
          expect(find.text(l10n.actionLogImmutableTitle), findsNothing);
          expect(calls.calls(_list), 0, reason: 'refused without a request');
          return;
        }

        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(find.byType(KezinTable<ActionLogEntry>), findsOneWidget);
        expect(find.text(l10n.actionLogTitle), findsWidgets);
        // R6, AC6: the screen says the log cannot be changed.
        expect(find.text(l10n.actionLogImmutableTitle), findsOneWidget);
        expect(calls.calls(_list), 1);

        // R6: no edit or delete control, only these actions.
        final allowed = {
          l10n.complianceRefresh,
          l10n.complianceFiltersTitle,
          l10n.actionLogOpen,
        };
        final labels = actionLabels(tester);
        expect(labels, isNotEmpty);
        expect(
          labels.where((label) => !allowed.contains(label)),
          isEmpty,
          reason: 'the log offers no action beyond reading it (R6, AC6)',
        );
        // A17, AC13: the emergency admin's entries are marked.
        expect(find.text(l10n.actionLogSessionEmergency), findsWidgets);
      });
    }
  }

  testWidgets('opening an entry shows facts, details and chain hash only', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.moderator,
      path: _path,
      locale: const Locale('ru'),
    );
    final l10n = textsOf(const Locale('ru'));

    // The details action sits in the last column, which a 1016 px content
    // area scrolls to; a row opens the same dialog.
    final first = tester
        .widget<KezinTable<ActionLogEntry>>(
          find.byType(KezinTable<ActionLogEntry>),
        )
        .rows
        .first;
    await tester.tap(find.text(l10n.logActionName(first.action)).first);
    await settleAdmin(tester);

    expect(FakeCallControl.instance.calls(_get), 1);
    expect(find.text(l10n.actionLogEntryTitle), findsOneWidget);
    expect(find.text(l10n.actionLogDetailsTitle), findsOneWidget);
    expect(find.text(l10n.actionLogChainHashTitle), findsOneWidget);
    final labels = actionLabels(tester);
    expect(labels, contains(l10n.complianceClose));
    expect(
      labels.where(
        (label) =>
            label != l10n.complianceClose &&
            label != l10n.complianceRefresh &&
            label != l10n.complianceFiltersTitle &&
            label != l10n.actionLogOpen &&
            label != l10n.logOpenObject &&
            label != l10n.logOpenCase,
      ),
      isEmpty,
      reason: 'the entry has no edit or delete action (R6, AC6)',
    );

    await tester.tap(find.text(l10n.complianceClose));
    await settleAdmin(tester);
    expect(find.text(l10n.actionLogEntryTitle), findsNothing);
  });

  testWidgets('the emergency filter lists the emergency admin only', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));

    await tester.tap(find.text(l10n.complianceFiltersTitle));
    await settleAdmin(tester);
    // A17, AC13: the emergency option comes first in the panel.
    final emergency = find.widgetWithText(
      KezinCheckbox,
      l10n.actionLogFilterEmergency,
    );
    expect(emergency, findsOneWidget);
    final panelFields = find.descendant(
      of: find.byType(KezinDesktopFilterPanel),
      matching: find.byWidgetPredicate(
        (widget) => widget is KezinCheckbox || widget is KezinTextField,
      ),
    );
    expect(tester.widget(panelFields.first), isA<KezinCheckbox>());

    await tester.tap(emergency);
    await tester.pump();
    await tester.tap(find.text(l10n.complianceFilterApply));
    await settleAdmin(tester);

    final rows = tester
        .widget<KezinTable<ActionLogEntry>>(
          find.byType(KezinTable<ActionLogEntry>),
        )
        .rows;
    expect(rows, isNotEmpty);
    expect(rows.every((entry) => entry.actor.isEmergency), isTrue);
    expect(find.text(l10n.complianceFiltersActive), findsOneWidget);
  });

  testWidgets('a filter without a match shows the filtered empty state', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));

    await tester.tap(find.text(l10n.complianceFiltersTitle));
    await settleAdmin(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, l10n.actionLogFilterAction),
      'no.such.action',
    );
    await tester.tap(find.text(l10n.complianceFilterApply));
    await settleAdmin(tester);

    expect(find.text(l10n.actionLogEmptyFilteredTitle), findsOneWidget);
    expect(find.text(l10n.actionLogEmptyTitle), findsNothing);
  });

  testWidgets('first load shows the table loading, then the entries', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      prepare: (_) => FakeCallControl.instance.hold(_list),
    );

    final table = find.byType(KezinTable<ActionLogEntry>);
    expect(tester.widget<KezinTable<ActionLogEntry>>(table).loading, isTrue);
    expect(tester.widget<KezinTable<ActionLogEntry>>(table).rows, isEmpty);

    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(tester.widget<KezinTable<ActionLogEntry>>(table).loading, isFalse);
    expect(tester.widget<KezinTable<ActionLogEntry>>(table).rows, isNotEmpty);
  });

  testWidgets('a failed first load shows the error with a retry', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      prepare: (_) => FakeCallControl.instance.failNext(_list),
    );
    final l10n = textsOf(const Locale('en'));

    expect(find.text(l10n.complianceErrorTitle), findsOneWidget);
    expect(find.text(l10n.actionLogImmutableTitle), findsOneWidget);

    await tester.tap(find.text(l10n.complianceRetry));
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsNothing);
    expect(FakeCallControl.instance.calls(_list), 2);
    expect(find.text(l10n.actionLogOpen), findsWidgets);
  });

  testWidgets('a failed reload keeps the entries on the screen', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    FakeCallControl.instance.failNext(_list);

    await tester.tap(find.text(l10n.complianceRefresh));
    await settleAdmin(tester);

    expect(FakeCallControl.instance.calls(_list), 2);
    expect(find.text(l10n.actionLogOpen), findsWidgets);
    expect(find.byType(AdminNotAvailableState), findsNothing);
  });

  testWidgets('a 403 from the server is the not-available state', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      prepare: (_) => FakeCallControl.instance.failNext(
        _list,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      ),
    );

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.byType(KezinTable<ActionLogEntry>), findsNothing);
  });

  testWidgets('Refresh loads on its own button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.moderator,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    final refresh = pageButton(l10n.complianceRefresh);

    await expectActionLoadsOnItsButton(
      tester,
      button: refresh,
      operation: _list,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: refresh,
      operation: _list,
    );
  });
}
