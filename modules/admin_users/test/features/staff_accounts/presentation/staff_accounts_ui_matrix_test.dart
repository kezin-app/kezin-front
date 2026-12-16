// The fakes' operation names live in the support package's src/.

import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_users/features/staff_accounts/data/datasources/fake_staff_account_remote_data_source.dart';
import 'package:admin_users/admin_users.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/extensions/staff_account_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/pump_users_routes.dart';
import '../../../helpers/users_ui.dart';

const _path = '/home/users/staff';

/// One seeded row of the staff fake and what BRQ-13 4.2, R11 and the
/// decisions of Story 203.6 let the super admin do with it.
class _Row {
  const _Row(
    this.name, {
    required this.state,
    required this.role,
    this.own = false,
    this.emergency = false,
  });

  final String name;
  final StaffAccountState state;
  final AdminStaffRole role;
  final bool own;
  final bool emergency;
}

const _rows = [
  _Row(
    'Staff superAdmin',
    state: StaffAccountState.active,
    role: AdminStaffRole.superAdmin,
    own: true,
  ),
  _Row(
    'Emergency admin',
    state: StaffAccountState.active,
    role: AdminStaffRole.superAdmin,
    emergency: true,
  ),
  _Row(
    'Admin A.',
    state: StaffAccountState.active,
    role: AdminStaffRole.admin,
  ),
  _Row(
    'Moderator M.',
    state: StaffAccountState.active,
    role: AdminStaffRole.moderator,
  ),
  _Row(
    'Support S.',
    state: StaffAccountState.locked,
    role: AdminStaffRole.support,
  ),
  _Row(
    'New hire',
    state: StaffAccountState.invited,
    role: AdminStaffRole.moderator,
  ),
  _Row(
    'Former S.',
    state: StaffAccountState.disabled,
    role: AdminStaffRole.support,
  ),
];

Future<AdminTestRouter> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  AdminStaffRole role = AdminStaffRole.superAdmin,
}) async {
  await startUsersEnvironment(role);
  final router = await pumpUsersRoutes(tester, path: _path, locale: locale);
  await settleAdmin(tester);
  return router;
}

Finder _rowAction(
  AdminUsersLocalizations l10n,
  String action,
  String name,
) => rowMenuWith(
  l10n.staffActionSemantics(l10n.staffColumnActions, name),
  action,
);

/// Opens the menu of the row [name] and chooses [action].
Future<void> _choose(
  WidgetTester tester,
  AdminUsersLocalizations l10n,
  String action,
  String name,
) async {
  await tapAndSettle(tester, _rowAction(l10n, action, name));
  await tapAndSettle(tester, find.text(action).last);
}

void main() {
  group('role matrix (BRQ-13 4.2, R11, A17, Q-ADMIN-USERS-4)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      for (final role in AdminStaffRole.values) {
        final allowed = role == AdminStaffRole.superAdmin;
        testWidgets(
          '${role.name} ${allowed ? 'sees' : 'cannot open'} the staff '
          'accounts in ${locale.languageCode}',
          (tester) async {
            await _open(tester, locale: locale, role: role);
            final rules = [
              ShownWhen<AdminStaffRole>(
                'the staff table',
                brq: 'BRQ-13 4.2 Admin: staff accounts; R11',
                when: {AdminStaffRole.superAdmin},
                finder: () => find.byType(KezinTable<StaffAccount>),
              ),
              ShownWhen<AdminStaffRole>(
                'the create button',
                brq: 'BRQ-13 4.3, A17',
                when: {AdminStaffRole.superAdmin},
                finder: () => buttonLabelled(l10n.staffCreate),
              ),
              ShownWhen<AdminStaffRole>(
                'the not-available state',
                brq: 'BRQ-13 R11; Q-ADMIN-USERS-5',
                when: {
                  AdminStaffRole.admin,
                  AdminStaffRole.moderator,
                  AdminStaffRole.support,
                },
                finder: () => find.byType(AdminNotAvailableState),
              ),
              ShownWhen<AdminStaffRole>(
                'the row actions',
                brq: 'BRQ-13 4.3, A17',
                when: {AdminStaffRole.superAdmin},
                finder: () => find.byType(KezinTableRowMenu),
              ),
            ];
            expectShownWhen(rules, role);
            expect(
              FakeCallControl.instance.calls(
                FakeStaffAccountRemoteDataSource.listOp,
              ),
              allowed ? 1 : 0,
              reason:
                  'only the super admin requests the list (203-6 decisions)',
            );
          },
        );
      }
    }
  });

  group('account state matrix (BRQ-13 4.3, A17, D-33, Q-ADMIN-USERS-4)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      testWidgets('each row offers exactly its actions in '
          '${locale.languageCode}', (tester) async {
        tester.view.physicalSize = const Size(1016, 900);
        await _open(tester, locale: locale);
        expect(find.byType(KezinTable<StaffAccount>), findsOneWidget);
        for (final row in _rows) {
          final shown = [
            ShownWhen<_Row>(
              'role change of ${row.name}',
              brq: 'Q-ADMIN-USERS-4: no self change',
              when: {
                for (final r in _rows)
                  if (!r.own) r,
              },
              finder: () => _rowAction(
                l10n,
                l10n.staffRoleChangeTitle,
                row.name,
              ),
            ),
            ShownWhen<_Row>(
              'disable of ${row.name}',
              brq: 'Q-ADMIN-USERS-4: no self-disable; disabled -> enable',
              when: {
                for (final r in _rows)
                  if (!r.own && r.state != StaffAccountState.disabled) r,
              },
              finder: () => _rowAction(l10n, l10n.staffDisableAction, row.name),
            ),
            ShownWhen<_Row>(
              'enable of ${row.name}',
              brq: 'Q-ADMIN-USERS-4',
              when: {
                for (final r in _rows)
                  if (r.state == StaffAccountState.disabled) r,
              },
              finder: () => _rowAction(l10n, l10n.staffEnableAction, row.name),
            ),
            ShownWhen<_Row>(
              'sign out of ${row.name}',
              brq: 'BRQ-13 R11',
              when: {..._rows},
              finder: () => _rowAction(l10n, l10n.staffRevokeTitle, row.name),
            ),
            ShownWhen<_Row>(
              'new link of ${row.name}',
              brq: 'D-33',
              when: {..._rows},
              finder: () => _rowAction(l10n, l10n.staffReissueTitle, row.name),
            ),
          ];
          expectShownWhen(shown, row);
        }
        // States and the emergency marker.
        for (final state in StaffAccountState.values) {
          expect(
            find.text(state.label(l10n)),
            findsWidgets,
            reason: 'a row in the ${state.name} state shows its label',
          );
        }
        expect(
          find.text(l10n.staffEmergencyMarker),
          findsOneWidget,
          reason: 'only the emergency account carries the marker (203-6)',
        );
        expect(find.text(l10n.staffNeverSignedIn), findsWidgets);
      });
    }

    testWidgets('no MFA state or reset exists (Q13)', (tester) async {
      await _open(tester);
      expect(
        find.textContaining(RegExp('MFA|TOTP', caseSensitive: false)),
        findsNothing,
      );
    });
  });

  group('screen states', () {
    testWidgets('first load shows skeleton rows, then the rows', (
      tester,
    ) async {
      await startUsersEnvironment(AdminStaffRole.superAdmin);
      FakeCallControl.instance.hold(FakeStaffAccountRemoteDataSource.listOp);
      await pumpUsersRoutes(tester, path: _path);
      await pumpFirstFrames(tester);
      expect(tableSkeletonRows, findsWidgets);
      FakeCallControl.instance.release(FakeStaffAccountRemoteDataSource.listOp);
      await settleAdmin(tester);
      expect(find.text('Admin A.'), findsOneWidget);
    });

    testWidgets('a failing list shows the error state with retry', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.superAdmin);
      FakeCallControl.instance.failNext(
        FakeStaffAccountRemoteDataSource.listOp,
      );
      await pumpUsersRoutes(tester, path: _path);
      await settleAdmin(tester);
      expect(find.text(l10n.usersErrorTitle), findsOneWidget);
      expect(find.text('Admin A.'), findsNothing);
      await tapAndSettle(tester, buttonLabelled(l10n.usersRetry));
      expect(find.text('Admin A.'), findsOneWidget);
      expect(find.text(l10n.usersErrorTitle), findsNothing);
    });

    testWidgets('a failed reload keeps the rows', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      FakeCallControl.instance.failNext(
        FakeStaffAccountRemoteDataSource.listOp,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.usersRefresh));
      expect(find.text('Admin A.'), findsOneWidget);
      expect(find.text(l10n.usersErrorTitle), findsNothing);
    });

    testWidgets('a 403 from the server is the not-available state', (
      tester,
    ) async {
      await startUsersEnvironment(AdminStaffRole.superAdmin);
      FakeCallControl.instance.failNext(
        FakeStaffAccountRemoteDataSource.listOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await pumpUsersRoutes(tester, path: _path);
      await settleAdmin(tester);
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.byType(KezinTable<StaffAccount>), findsNothing);
    });
  });

  group('dialogs and forms', () {
    testWidgets('create: invalid input sends nothing and marks the fields', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.staffCreate));
      await tapAndSettle(tester, dialogButton(l10n.staffCreateSubmit));
      expect(
        FakeCallControl.instance.calls(
          FakeStaffAccountRemoteDataSource.createOp,
        ),
        0,
      );
      expect(find.text(l10n.staffEmailInvalid), findsOneWidget);
      expect(find.text(l10n.staffNameInvalid), findsOneWidget);
      expect(
        find.descendant(of: openDialog, matching: find.byType(KezinBanner)),
        findsNothing,
      );
    });

    testWidgets('create: the emergency checkbox is off unless super admin', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.staffCreate));
      final checkbox = find.descendant(
        of: openDialog,
        matching: find.byType(KezinCheckbox),
      );
      expect(checkbox, findsOneWidget);
      expect(
        tester.widget<KezinCheckbox>(checkbox).availability,
        KezinFieldAvailability.disabled,
        reason: 'the default role is moderator (203-6)',
      );
      expect(
        find.byType(KezinSwitch),
        findsNothing,
        reason: 'consents are checkboxes',
      );
    });

    testWidgets('cancel changes nothing and sends nothing', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _choose(tester, l10n, l10n.staffDisableAction, 'Admin A.');
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.dialogCancel));
      expect(openDialog, findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeStaffAccountRemoteDataSource.disableOp,
        ),
        0,
      );
      expect(
        _rowAction(l10n, l10n.staffDisableAction, 'Admin A.'),
        findsOneWidget,
        reason: 'the account is still active',
      );
    });

    testWidgets('a reason below five characters is refused in the form', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _choose(tester, l10n, l10n.staffRevokeTitle, 'Admin A.');
      await enterReason(tester, 'no');
      await tapAndSettle(tester, dialogButton(l10n.staffRevokeSubmit));
      expect(
        FakeCallControl.instance.calls(
          FakeStaffAccountRemoteDataSource.revokeSessionsOp,
        ),
        0,
      );
      expect(find.text(l10n.reasonError(1000)), findsOneWidget);
    });
  });

  group('result feedback', () {
    testWidgets('a disable ends in a snackbar and the Enable button', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _choose(tester, l10n, l10n.staffDisableAction, 'Admin A.');
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.staffDisableSubmit));
      expect(find.text(l10n.staffDisabled), findsOneWidget);
      expect(
        _rowAction(l10n, l10n.staffEnableAction, 'Admin A.'),
        findsOneWidget,
      );
      expect(
        _rowAction(l10n, l10n.staffDisableAction, 'Admin A.'),
        findsNothing,
      );
    });

    testWidgets('a new link opens the one-time link dialog', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _choose(tester, l10n, l10n.staffReissueTitle, 'Moderator M.');
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.staffReissueSubmit));
      expect(dialogButton(l10n.staffLinkCopy), findsOneWidget);
      await tapAndSettle(tester, dialogButton(l10n.staffLinkDone));
      expect(openDialog, findsNothing);
    });
  });

  group('loading on the button that started the action', () {
    final actions =
        <
          ({
            String name,
            String op,
            String row,
            String Function(AdminUsersLocalizations l) open,
            String Function(AdminUsersLocalizations l) submit,
          })
        >[
          (
            name: 'change role',
            op: FakeStaffAccountRemoteDataSource.changeRoleOp,
            row: 'Admin A.',
            open: (l) => l.staffRoleChangeTitle,
            submit: (l) => l.staffRoleChangeSubmit,
          ),
          (
            name: 'disable',
            op: FakeStaffAccountRemoteDataSource.disableOp,
            row: 'Admin A.',
            open: (l) => l.staffDisableAction,
            submit: (l) => l.staffDisableSubmit,
          ),
          (
            name: 'enable',
            op: FakeStaffAccountRemoteDataSource.enableOp,
            row: 'Former S.',
            open: (l) => l.staffEnableAction,
            submit: (l) => l.staffEnableSubmit,
          ),
          (
            name: 'sign out everywhere',
            op: FakeStaffAccountRemoteDataSource.revokeSessionsOp,
            row: 'Admin A.',
            open: (l) => l.staffRevokeTitle,
            submit: (l) => l.staffRevokeSubmit,
          ),
          (
            name: 'new setup link',
            op: FakeStaffAccountRemoteDataSource.reissueSetupLinkOp,
            row: 'Admin A.',
            open: (l) => l.staffReissueTitle,
            submit: (l) => l.staffReissueSubmit,
          ),
        ];
    for (final action in actions) {
      for (final failing in [false, true]) {
        testWidgets(
          '${action.name} dialog button, ${failing ? 'failure' : 'success'}',
          (tester) async {
            final l10n = usersL10n(const Locale('en'));
            await _open(tester);
            final openLabel = action.open(l10n);
            await _choose(tester, l10n, openLabel, action.row);
            await enterReason(tester);
            await expectActionLoadsOnItsButton(
              tester,
              button: dialogButton(action.submit(l10n)),
              operation: action.op,
              failWith: failing
                  ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
                  : null,
            );
          },
        );
      }
    }

    for (final failing in [false, true]) {
      testWidgets('create dialog button, ${failing ? 'failure' : 'success'}', (
        tester,
      ) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester);
        await tapAndSettle(tester, buttonLabelled(l10n.staffCreate));
        await tester.enterText(dialogFields.at(0), 'new.person@example.test');
        await tester.enterText(dialogFields.at(1), 'New Person');
        await tester.pump();
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.staffCreateSubmit),
          operation: FakeStaffAccountRemoteDataSource.createOp,
          failWith: failing
              ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
              : null,
        );
      });
    }
  });

  group('layout', () {
    for (final locale in adminTestLocales) {
      testWidgets('lays out without overflow in ${locale.languageCode}', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        expect(find.byType(KezinTable<StaffAccount>), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
