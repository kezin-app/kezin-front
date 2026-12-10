import 'package:admin_compliance/src/features/access_log/data/datasources/access_log_remote_data_source.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/access_log/data/datasources/fake_access_log_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

const _path = '/home/compliance/access-log';
const _list = FakeAccessLogRemoteDataSource.listOp;

/// BRQ-13 R7, 4.2 and the decision of 207-1: the access log is read by super
/// admin and admin only; moderator and support never open it. Reading it is
/// logged, entries are removed after 12 months and cannot be edited or
/// deleted (R6, AC6), so refresh and filters are the only actions.
const _readers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;

    for (final role in AdminStaffRole.values) {
      testWidgets('access log for $role in $code', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );
        final calls = FakeCallControl.instance;

        if (!_readers.contains(role)) {
          expect(find.byType(AdminNotAvailableState), findsOneWidget);
          expect(find.byType(KezinTable<AccessLogEntry>), findsNothing);
          expect(find.text(l10n.accessLogNoticeTitle), findsNothing);
          expect(calls.calls(_list), 0, reason: 'refused without a request');
          return;
        }

        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(find.byType(KezinTable<AccessLogEntry>), findsOneWidget);
        expect(find.text(l10n.accessLogTitle), findsWidgets);
        // R7: the 12-month removal and the fact that reading is logged.
        expect(find.text(l10n.accessLogNoticeTitle), findsOneWidget);
        expect(find.text(l10n.accessLogNoticeMessage), findsOneWidget);
        expect(calls.calls(_list), 1);
        for (final column in [
          l10n.accessLogColumnTime,
          l10n.accessLogColumnActor,
          l10n.accessLogColumnKind,
          l10n.accessLogColumnObject,
          l10n.accessLogColumnReason,
          l10n.accessLogColumnRemoved,
        ]) {
          expect(find.text(column), findsWidgets, reason: column);
        }

        // R6, AC6: no edit or delete control.
        final allowed = {
          l10n.complianceBack,
          l10n.complianceRefresh,
          l10n.complianceFiltersTitle,
        };
        expect(
          actionLabels(tester).where((label) => !allowed.contains(label)),
          isEmpty,
          reason: 'the log offers no action beyond reading it (R6, AC6)',
        );
      });
    }
  }

  testWidgets('reading the access log is logged (R7)', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );

    final source = sl<AccessLogRemoteDataSource>();
    expect(
      (source as FakeAccessLogRemoteDataSource).readsLogged,
      1,
      reason: 'opening the screen reads the log once and the read is logged',
    );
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
      find.widgetWithText(KezinTextField, l10n.actionLogFilterActor),
      '99999999-9999-4999-8999-999999999999',
    );
    await tester.tap(find.text(l10n.complianceFilterApply));
    await settleAdmin(tester);

    expect(find.text(l10n.accessLogEmptyFilteredTitle), findsOneWidget);
    expect(find.text(l10n.accessLogEmptyTitle), findsNothing);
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

    final table = find.byType(KezinTable<AccessLogEntry>);
    expect(tester.widget<KezinTable<AccessLogEntry>>(table).loading, isTrue);

    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(tester.widget<KezinTable<AccessLogEntry>>(table).loading, isFalse);
    expect(tester.widget<KezinTable<AccessLogEntry>>(table).rows, isNotEmpty);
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

    await tester.tap(find.text(l10n.complianceRetry));
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsNothing);
    expect(FakeCallControl.instance.calls(_list), 2);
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

    final table = find.byType(KezinTable<AccessLogEntry>);
    expect(tester.widget<KezinTable<AccessLogEntry>>(table).rows, isNotEmpty);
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
  });

  testWidgets('Refresh loads on its own button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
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
