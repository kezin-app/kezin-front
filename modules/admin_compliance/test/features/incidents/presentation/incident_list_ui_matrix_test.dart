import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/incidents/data/datasources/fake_incident_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/compliance_ui.dart';

const _path = '/home/compliance/incidents';
const _list = FakeIncidentRemoteDataSource.listOp;
const _create = FakeIncidentRemoteDataSource.createOp;

/// BRQ-13 4.2, S5, A14, R6, R10 and decisions of 208-1: the incident list is
/// for super admin and admin; moderator and support never open it. Entries
/// cannot be edited or deleted, so register, refresh and open are the only
/// actions. An overdue deadline is marked from the server's flag.
const _readers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

Future<void> _fillRegister(
  WidgetTester tester,
  AdminComplianceLocalizations l10n,
) async {
  Future<void> type(String label, String text) async {
    await tester.enterText(
      find.widgetWithText(KezinTextField, label).first,
      text,
    );
  }

  await type(l10n.incidentFieldTitle, 'Backup on a public bucket');
  await tester.enterText(
    find.widgetWithText(KezinTextArea, l10n.incidentFieldDescription),
    'A database backup was readable without a key.',
  );
  await type(l10n.incidentFieldResponsible, 'Aigerim Admin');
  await type(l10n.incidentFieldSystems, 'Mobile API, Storage');
  await tester.pump();
}

void main() {
  for (final locale in complianceLocales) {
    final l10n = textsOf(locale);
    final code = locale.languageCode;

    for (final role in AdminStaffRole.values) {
      testWidgets('incident list for $role in $code', (tester) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );
        final calls = FakeCallControl.instance;

        if (!_readers.contains(role)) {
          expect(find.byType(AdminNotAvailableState), findsOneWidget);
          expect(find.byType(KezinTable<IncidentSummary>), findsNothing);
          expect(pageButton(l10n.incidentsRegister), findsNothing);
          expect(calls.calls(_list), 0, reason: 'refused without a request');
          return;
        }

        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(find.byType(KezinTable<IncidentSummary>), findsOneWidget);
        expect(pageButton(l10n.incidentsRegister), findsOneWidget);
        // R6: the screen says entries cannot be changed.
        expect(find.text(l10n.incidentsImmutableTitle), findsOneWidget);
        // Every state of the seeded incidents is listed.
        for (final status in [
          IncidentStatus.open,
          IncidentStatus.contained,
          IncidentStatus.authorityNotified,
          IncidentStatus.closed,
        ]) {
          expect(
            find.text(status.label(l10n)),
            findsWidgets,
            reason: '$status incident is listed',
          );
        }
        // R10, NFR-11: exactly the overdue incident is marked.
        expect(
          find.textContaining(l10n.incidentsOverdue),
          findsOneWidget,
          reason: 'only the incident with the server overdue flag is marked',
        );
        final allowed = {
          l10n.complianceBack,
          l10n.complianceRefresh,
          l10n.incidentsRegister,
          l10n.incidentsOpen,
        };
        expect(
          actionLabels(tester).where((label) => !allowed.contains(label)),
          isEmpty,
          reason: 'no edit or delete action on an incident entry (R6)',
        );
      });
    }
  }

  testWidgets('the status filter narrows the list', (tester) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));

    await tester.tap(
      find.widgetWithText(KezinSelectField<int>, l10n.incidentsColumnStatus),
    );
    await settleAdmin(tester);
    await tester.tap(find.text(IncidentStatus.closed.label(l10n)).last);
    await settleAdmin(tester);

    final rows = tester
        .widget<KezinTable<IncidentSummary>>(
          find.byType(KezinTable<IncidentSummary>),
        )
        .rows;
    expect(rows, isNotEmpty);
    expect(rows.every((row) => row.status == IncidentStatus.closed), isTrue);
    expect(find.textContaining(l10n.incidentsOverdue), findsNothing);
  });

  testWidgets('a status with no incident shows the filtered empty state', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));

    await tester.tap(
      find.widgetWithText(KezinSelectField<int>, l10n.incidentsColumnStatus),
    );
    await settleAdmin(tester);
    await tester.tap(find.text(IncidentStatus.remediated.label(l10n)).last);
    await settleAdmin(tester);

    expect(find.text(l10n.incidentsEmptyFilteredTitle), findsOneWidget);
  });

  testWidgets('first load, error with retry and reload failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
      prepare: (_) => FakeCallControl.instance
        ..hold(_list)
        ..failNext(_list),
    );
    final l10n = textsOf(const Locale('en'));
    final table = find.byType(KezinTable<IncidentSummary>);
    expect(tester.widget<KezinTable<IncidentSummary>>(table).loading, isTrue);

    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(find.text(l10n.complianceErrorTitle), findsOneWidget);

    await tester.tap(find.text(l10n.complianceRetry));
    await settleAdmin(tester);
    expect(tester.widget<KezinTable<IncidentSummary>>(table).rows, isNotEmpty);

    FakeCallControl.instance.failNext(_list);
    await tester.tap(find.text(l10n.complianceRefresh));
    await settleAdmin(tester);
    expect(
      tester.widget<KezinTable<IncidentSummary>>(table).rows,
      isNotEmpty,
      reason: 'a failed reload keeps the incidents',
    );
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

  testWidgets('Register loads on the dialog button, success and failure', (
    tester,
  ) async {
    final router = await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
    );
    final l10n = textsOf(const Locale('en'));
    await tester.tap(pageButton(l10n.incidentsRegister));
    await settleAdmin(tester);
    await _fillRegister(tester, l10n);

    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.incidentRegisterSubmit),
      operation: _create,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    expect(find.text(l10n.incidentErrorTitle), findsOneWidget);
    await expectActionLoadsOnItsButton(
      tester,
      button: dialogButton(l10n.incidentRegisterSubmit),
      operation: _create,
    );
    // The new incident opens, with the server's deadline in the snackbar.
    expect(find.text(l10n.incidentChecklistTitle), findsOneWidget);
    expect(router.openedPaths, isEmpty);
  });

  testWidgets('Register checks the fields and cancel changes nothing', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
      path: _path,
      locale: const Locale('ru'),
    );
    final l10n = textsOf(const Locale('ru'));
    await tester.tap(pageButton(l10n.incidentsRegister));
    await settleAdmin(tester);

    await tester.tap(dialogButton(l10n.incidentRegisterSubmit));
    await settleAdmin(tester);
    expect(find.text(l10n.incidentFieldErrorTitle), findsOneWidget);
    expect(find.text(l10n.incidentFieldErrorDescription), findsOneWidget);
    expect(find.text(l10n.incidentFieldErrorResponsible), findsOneWidget);
    expect(find.text(l10n.incidentFieldErrorSystems), findsOneWidget);
    expect(FakeCallControl.instance.calls(_create), 0);

    await tester.tap(dialogButton(l10n.incidentRegisterCancel));
    await settleAdmin(tester);
    expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
    expect(FakeCallControl.instance.calls(_create), 0);
  });

  testWidgets('Refresh loads on its own button, success and failure', (
    tester,
  ) async {
    await pumpComplianceScreen(
      tester,
      role: AdminStaffRole.superAdmin,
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
