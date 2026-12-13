// The fakes' operation names live in the support package's src/.

import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/features/data_requests/data/datasources/fake_data_request_remote_data_source.dart';
import 'package:admin_users/admin_users.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/presentation/extensions/data_request_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/pump_users_routes.dart';
import '../../../helpers/users_ui.dart';

typedef _Fake = FakeDataRequestRemoteDataSource;

/// User 2 holds an executed export and a rejected deletion; user 1 none;
/// user 25 has no phone.
String _pathOf(int user) =>
    '/home/users/profile/${FakeUserSeed.idOf(user)}/data-requests';

Future<AdminTestRouter> _open(
  WidgetTester tester, {
  int user = 2,
  Locale locale = const Locale('en'),
  AdminStaffRole role = AdminStaffRole.admin,
}) async {
  await startUsersEnvironment(role);
  final router = await pumpUsersRoutes(
    tester,
    path: _pathOf(user),
    locale: locale,
  );
  await settleAdmin(tester);
  return router;
}

Future<void> _register(
  WidgetTester tester,
  AdminUsersLocalizations l10n,
  DataRequestKind kind,
) async {
  await tapAndSettle(tester, buttonLabelled(l10n.dsrCreate));
  if (kind == DataRequestKind.deletion) {
    await tester.tap(
      find.descendant(of: openDialog, matching: find.text(kind.label(l10n))),
    );
    await tester.pump();
  }
  await tapAndSettle(tester, dialogButton(l10n.dsrCreateSubmit));
}

Future<void> _enterCode(
  WidgetTester tester,
  AdminUsersLocalizations l10n, [
  String code = _Fake.code,
]) async {
  await tapAndSettle(tester, buttonLabelled(l10n.dsrEnterCode));
  await tester.enterText(dialogFields.first, code);
  await tester.pump();
}

void main() {
  group('role matrix (BRQ-13 4.2, A12; users.admin.yaml)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      for (final role in AdminStaffRole.values) {
        testWidgets('${role.name} in ${locale.languageCode}', (tester) async {
          await _open(tester, locale: locale, role: role);
          const readers = {
            AdminStaffRole.superAdmin,
            AdminStaffRole.admin,
            AdminStaffRole.support,
          };
          const managers = {AdminStaffRole.superAdmin, AdminStaffRole.admin};
          expectShownWhen([
            ShownWhen<AdminStaffRole>(
              'the requests table',
              brq: 'BRQ-13 4.2 Support reads; S3 step 3',
              when: readers,
              finder: () => find.byType(KezinTable<DataRequest>),
            ),
            ShownWhen<AdminStaffRole>(
              'the not-available state',
              brq: 'BRQ-13 4.2 Moderator cannot export or delete',
              when: {AdminStaffRole.moderator},
              finder: () => find.byType(AdminNotAvailableState),
            ),
            ShownWhen<AdminStaffRole>(
              'the register button',
              brq: 'BRQ-13 4.2 Admin runs export and deletion; Support cannot',
              when: managers,
              finder: () => buttonLabelled(l10n.dsrCreate),
            ),
            ShownWhen<AdminStaffRole>(
              'the actions column',
              brq: 'BRQ-13 4.2; create_data_subject_request roles',
              when: managers,
              finder: () => find.text(l10n.dsrColumnActions),
            ),
            ShownWhen<AdminStaffRole>(
              'the kept-data note',
              brq: 'BRQ-13 A11, R8',
              when: readers,
              finder: () => find.text(l10n.dsrKeptNote),
            ),
          ], role);
          expect(
            FakeCallControl.instance.calls(_Fake.listOp),
            role == AdminStaffRole.moderator ? 0 : 1,
            reason: 'a moderator gets no request (203-3 decisions)',
          );
        });
      }
    }
  });

  group('request statuses (BRQ-13 4.6, A12, R8)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      testWidgets('executed and rejected rows carry no action in '
          '${locale.languageCode}', (tester) async {
        await _open(tester, locale: locale);
        expect(
          find.text(DataRequestStatus.executed.label(l10n)),
          findsOneWidget,
        );
        expect(
          find.text(DataRequestStatus.rejected.label(l10n)),
          findsOneWidget,
        );
        expect(buttonLabelled(l10n.dsrEnterCode), findsNothing);
        expect(buttonLabelled(l10n.dsrExecuteExport), findsNothing);
        expect(buttonLabelled(l10n.dsrExecuteDeletion), findsNothing);
        expect(find.text(l10n.dsrJobRejected), findsOneWidget);
        expect(
          find.text(l10n.dsrNoDueDate),
          findsOneWidget,
          reason: 'a rejected request has no deadline',
        );
      });
    }

    for (final kind in DataRequestKind.values) {
      testWidgets('a ${kind.name} goes awaiting, verified, executed', (
        tester,
      ) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester, user: 1);
        expect(find.text(l10n.dsrEmptyTitle), findsOneWidget);
        await _register(tester, l10n, kind);
        expect(find.text(l10n.dsrCodeSent), findsOneWidget);
        expectShownWhen([
          ShownWhen<DataRequestStatus>(
            'the enter-code button',
            brq: 'BRQ-13 A12',
            when: {DataRequestStatus.awaitingVerification},
            finder: () => buttonLabelled(l10n.dsrEnterCode),
          ),
          ShownWhen<DataRequestStatus>(
            'the run button',
            brq: 'BRQ-13 A12: only a verified request runs',
            when: {DataRequestStatus.verified},
            finder: () => buttonLabelled(
              kind == DataRequestKind.export
                  ? l10n.dsrExecuteExport
                  : l10n.dsrExecuteDeletion,
            ),
          ),
          ShownWhen<DataRequestStatus>(
            'the awaiting state',
            brq: 'BRQ-13 A12',
            when: {DataRequestStatus.awaitingVerification},
            finder: () =>
                find.text(DataRequestStatus.awaitingVerification.label(l10n)),
          ),
        ], DataRequestStatus.awaitingVerification);

        await _enterCode(tester, l10n);
        await tapAndSettle(tester, dialogButton(l10n.dsrVerifySubmit));
        expect(find.text(l10n.dsrVerified), findsOneWidget);
        final run = buttonLabelled(
          kind == DataRequestKind.export
              ? l10n.dsrExecuteExport
              : l10n.dsrExecuteDeletion,
        );
        expect(run, findsOneWidget);
        expect(buttonLabelled(l10n.dsrEnterCode), findsNothing);

        await tapAndSettle(tester, run);
        await tapAndSettle(
          tester,
          dialogButton(
            kind == DataRequestKind.export
                ? l10n.dsrExecuteExport
                : l10n.dsrExecuteDeletion,
          ),
        );
        expect(
          find.text(
            kind == DataRequestKind.export
                ? l10n.dsrExportStarted
                : l10n.dsrDeletionStarted,
          ),
          findsOneWidget,
        );
        expect(run, findsNothing, reason: 'an executed request has no action');
        expect(
          find.text(DataRequestStatus.executed.label(l10n)),
          findsOneWidget,
        );
        // The deadline is the server's date, shown in the job column.
        expect(find.text(l10n.dsrNoDueDate), findsNothing);
      });
    }
  });

  group('dialogs and forms', () {
    testWidgets('a code of fewer than six digits sends nothing', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 1);
      await _register(tester, l10n, DataRequestKind.export);
      await _enterCode(tester, l10n, '123');
      await tapAndSettle(tester, dialogButton(l10n.dsrVerifySubmit));
      expect(FakeCallControl.instance.calls(_Fake.verifyOp), 0);
      expect(
        find.descendant(of: openDialog, matching: find.byType(KezinBanner)),
        findsOneWidget,
      );
    });

    testWidgets('a wrong code shows the error and keeps the dialog', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 1);
      await _register(tester, l10n, DataRequestKind.export);
      await _enterCode(tester, l10n, '000000');
      await tapAndSettle(tester, dialogButton(l10n.dsrVerifySubmit));
      expect(FakeCallControl.instance.calls(_Fake.verifyOp), 1);
      expect(openDialog, findsOneWidget);
      expect(
        find.descendant(of: openDialog, matching: find.byType(KezinBanner)),
        findsOneWidget,
      );
    });

    testWidgets('an account without a phone cannot be registered (A12)', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 25);
      await _register(tester, l10n, DataRequestKind.export);
      expect(openDialog, findsOneWidget);
      expect(
        find.descendant(of: openDialog, matching: find.byType(KezinBanner)),
        findsOneWidget,
      );
    });

    testWidgets('cancel registers nothing', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 1);
      await tapAndSettle(tester, buttonLabelled(l10n.dsrCreate));
      await tapAndSettle(tester, dialogButton(l10n.dialogCancel));
      expect(openDialog, findsNothing);
      expect(FakeCallControl.instance.calls(_Fake.createOp), 0);
      expect(find.text(l10n.dsrEmptyTitle), findsOneWidget);
    });

    testWidgets('cancel of the run dialog executes nothing', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 1);
      await _register(tester, l10n, DataRequestKind.export);
      await _enterCode(tester, l10n);
      await tapAndSettle(tester, dialogButton(l10n.dsrVerifySubmit));
      await tapAndSettle(tester, buttonLabelled(l10n.dsrExecuteExport));
      await tapAndSettle(tester, dialogButton(l10n.dialogCancel));
      expect(FakeCallControl.instance.calls(_Fake.executeOp), 0);
      expect(buttonLabelled(l10n.dsrExecuteExport), findsOneWidget);
    });

    testWidgets('the code field takes digits only, six at most', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 1);
      await _register(tester, l10n, DataRequestKind.export);
      await _enterCode(tester, l10n, '12 34-56x78');
      await tester.pump();
      expect(find.text('123456'), findsOneWidget);
    });
  });

  group('loading on the button that started the action', () {
    for (final failing in [false, true]) {
      final failWith = failing
          ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
          : null;
      final outcome = failing ? 'failure' : 'success';
      testWidgets('register dialog button, $outcome', (tester) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester, user: 1);
        await tapAndSettle(tester, buttonLabelled(l10n.dsrCreate));
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.dsrCreateSubmit),
          operation: _Fake.createOp,
          failWith: failWith,
        );
      });
      testWidgets('code dialog button, $outcome', (tester) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester, user: 1);
        await _register(tester, l10n, DataRequestKind.export);
        await _enterCode(tester, l10n);
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.dsrVerifySubmit),
          operation: _Fake.verifyOp,
          failWith: failWith,
        );
      });
      testWidgets('run dialog button, $outcome', (tester) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester, user: 1);
        await _register(tester, l10n, DataRequestKind.export);
        await _enterCode(tester, l10n);
        await tapAndSettle(tester, dialogButton(l10n.dsrVerifySubmit));
        await tapAndSettle(tester, buttonLabelled(l10n.dsrExecuteExport));
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.dsrExecuteExport),
          operation: _Fake.executeOp,
          failWith: failWith,
        );
      });
    }
  });

  group('screen states', () {
    testWidgets('first load shows skeleton rows', (tester) async {
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.hold(_Fake.listOp);
      await pumpUsersRoutes(tester, path: _pathOf(2));
      await pumpFirstFrames(tester);
      expect(tableSkeletonRows, findsWidgets);
      FakeCallControl.instance.release(_Fake.listOp);
      await settleAdmin(tester);
      expect(tableSkeletonRows, findsNothing);
    });

    testWidgets('a failing list shows the error state with retry', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.failNext(_Fake.listOp);
      await pumpUsersRoutes(tester, path: _pathOf(2));
      await settleAdmin(tester);
      expect(find.text(l10n.usersErrorTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.usersRetry));
      expect(find.text(l10n.usersErrorTitle), findsNothing);
      expect(find.text(l10n.dsrStatusExecuted), findsOneWidget);
    });

    testWidgets('a failed reload keeps the rows', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      FakeCallControl.instance.failNext(_Fake.listOp);
      await tapAndSettle(tester, buttonLabelled(l10n.usersRefresh));
      expect(find.text(l10n.usersErrorTitle), findsNothing);
      expect(find.text(l10n.dsrStatusExecuted), findsOneWidget);
    });

    testWidgets('a 403 from the server is the not-available state', (
      tester,
    ) async {
      await startUsersEnvironment(AdminStaffRole.support);
      FakeCallControl.instance.failNext(
        _Fake.listOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await pumpUsersRoutes(tester, path: _pathOf(2));
      await settleAdmin(tester);
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.byType(KezinTable<DataRequest>), findsNothing);
    });

    testWidgets('an unknown user shows "User not found"', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      await pumpUsersRoutes(
        tester,
        path: '/home/users/profile/00000000-0000-4000-8000-0000000000ff/data-requests',
      );
      await settleAdmin(tester);
      expect(find.text(l10n.profileNotFoundTitle), findsOneWidget);
      expect(find.text(l10n.usersErrorTitle), findsNothing);
    });
  });

  group('layout', () {
    for (final locale in adminTestLocales) {
      testWidgets('lays out without overflow in ${locale.languageCode}', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        expect(find.byType(KezinTable<DataRequest>), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
