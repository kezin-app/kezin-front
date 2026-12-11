// The fakes' operation names and store live in the support package's src/.

import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:admin_test_support/src/admin_users/features/account_deletions/data/datasources/fake_account_deletion_remote_data_source.dart';
import 'package:admin_users/src/common/config/constants/admin_users_navigation_paths.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:admin_users/src/features/account_deletions/presentation/extensions/account_deletion_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/pump_users_routes.dart';
import '../../../helpers/users_ui.dart';

const _path = '/home/users/deletions';
const _listOp = FakeAccountDeletionRemoteDataSource.listOp;

/// What the monitor shows per job of the seed: BRQ-13 4.6 Deletion job
/// (Requested, Sign-in blocked, Completed, Partially held), A11, R8.
class _Job {
  const _Job(this.number, this.status, {this.dueSoon = false, this.held});

  final int number;
  final AccountDeletionStatus status;
  final bool dueSoon;
  final String? held;

  String get userRef => FakeUserSeed.idOf(number).substring(28);
}

const _jobs = [
  _Job(15, AccountDeletionStatus.signInBlocked, dueSoon: true),
  _Job(18, AccountDeletionStatus.partiallyHeld, held: 'Open complaint'),
  _Job(10, AccountDeletionStatus.requested),
  _Job(20, AccountDeletionStatus.requested),
  _Job(25, AccountDeletionStatus.completed),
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

void main() {
  group('role matrix (BRQ-13 4.2, R8, A11; users.admin.yaml)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      for (final role in AdminStaffRole.values) {
        final allowed = role != AdminStaffRole.moderator;
        testWidgets(
          '${role.name} ${allowed ? 'reads' : 'cannot open'} the monitor in '
          '${locale.languageCode}',
          (tester) async {
            await _open(tester, locale: locale, role: role);
            expectShownWhen([
              ShownWhen<AdminStaffRole>(
                'the deletions table',
                brq: 'BRQ-13 R8; list_account_deletions roles',
                when: {
                  AdminStaffRole.superAdmin,
                  AdminStaffRole.admin,
                  AdminStaffRole.support,
                },
                finder: () => find.byType(KezinTable<AccountDeletion>),
              ),
              ShownWhen<AdminStaffRole>(
                'the not-available state',
                brq: 'BRQ-13 4.2; 203-4 decisions',
                when: {AdminStaffRole.moderator},
                finder: () => find.byType(AdminNotAvailableState),
              ),
              ShownWhen<AdminStaffRole>(
                'the refresh button',
                brq: 'BRQ-13 R8',
                when: {
                  AdminStaffRole.superAdmin,
                  AdminStaffRole.admin,
                  AdminStaffRole.support,
                },
                finder: () => buttonLabelled(l10n.usersRefresh),
              ),
            ], role);
            expect(
              FakeCallControl.instance.calls(_listOp),
              allowed ? 1 : 0,
              reason: 'a moderator is refused without a request (203-4)',
            );
          },
        );
      }
    }

    testWidgets('the navigation lists only what support can open', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      final router = await _open(tester, role: AdminStaffRole.support);
      expect(sectionLink(l10n.usersLinkDeletions), findsOneWidget);
      expect(sectionLink(l10n.usersLinkStaff), findsNothing);
      await tapAndSettle(tester, sectionLink(l10n.usersTitle));
      expect(router.openedPaths.last, AdminUsersNavigationPaths.search);
    });

    testWidgets('the monitor is read-only for every role (R6)', (tester) async {
      await _open(tester);
      // Only Refresh: no action on a deletion job.
      expect(find.byType(KezinButton), findsOneWidget);
      expect(find.byType(KezinTableRowMenu), findsNothing);
    });
  });

  group('deletion job states (BRQ-13 4.6, A11, R1, R8)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      testWidgets('each job shows its state, deadline and held scope in '
          '${locale.languageCode}', (tester) async {
        await _open(tester, locale: locale);
        for (final status in AccountDeletionStatus.values) {
          expect(
            find.text(status.label(l10n)),
            findsWidgets,
            reason: '${status.name} is a state of the deletion job',
          );
        }
        for (final job in _jobs) {
          expect(
            find.text(l10n.deletionUserRef(job.userRef)),
            findsOneWidget,
            reason: 'job of user ${job.number}',
          );
        }
        // "Due soon" marks open jobs the server flagged; a completed job
        // never carries it.
        final dueSoon = find.text(l10n.deletionDueSoon);
        expect(
          dueSoon,
          findsNWidgets(_jobs.where((j) => j.dueSoon).length),
          reason: 'only jobs the server flags and that are open',
        );
        for (final label in tester.widgetList<KezinStatusLabel>(
          find.widgetWithText(KezinStatusLabel, l10n.deletionDueSoon),
        )) {
          expect(
            label.tone,
            KezinStatusTone.error,
            reason: 'a deadline that is near is marked in red (R1)',
          );
        }
        expect(
          find.textContaining('Open complaint'),
          findsOneWidget,
          reason: 'the held scope of the partially held job',
        );
        expect(
          find.text(l10n.deletionNothingHeld),
          findsNWidgets(_jobs.length - 1),
        );
      });
    }

    testWidgets('the job past its deadline is first among the open ones (R1)', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      double top(_Job job) =>
          tester.getTopLeft(find.text(l10n.deletionUserRef(job.userRef))).dy;
      final open = _jobs.where(
        (j) => j.status != AccountDeletionStatus.completed,
      );
      final overdue = open.firstWhere((j) => j.dueSoon);
      for (final other in open.where((j) => j != overdue)) {
        expect(
          top(overdue),
          lessThan(top(other)),
          reason: 'the job past its deadline sorts before user ${other.number}',
        );
      }
    });

    testWidgets('a released hold turns the job back (placed/released)', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      expect(
        find.text(AccountDeletionStatus.partiallyHeld.label(l10n)),
        findsOneWidget,
      );
      final store = sl<FakeUsersStore>();
      final hold = store.holdsOf(FakeUserSeed.idOf(18)).first;
      store.releaseHold(
        FakeUserSeed.idOf(18),
        hold.holdId,
        hold.placedBy,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.usersRefresh));
      expect(
        find.text(AccountDeletionStatus.partiallyHeld.label(l10n)),
        findsNothing,
        reason: 'with no active hold the job is not partially held',
      );
    });
  });

  group('screen states', () {
    testWidgets('first load shows skeleton rows', (tester) async {
      await startUsersEnvironment(AdminStaffRole.superAdmin);
      FakeCallControl.instance.hold(_listOp);
      await pumpUsersRoutes(tester, path: _path);
      await pumpFirstFrames(tester);
      expect(tableSkeletonRows, findsWidgets);
      FakeCallControl.instance.release(_listOp);
      await settleAdmin(tester);
      expect(tableSkeletonRows, findsNothing);
    });

    testWidgets('empty monitor says nothing is waiting', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.superAdmin);
      sl<FakeUsersStore>().seedDeletions(const []);
      await pumpUsersRoutes(tester, path: _path);
      await settleAdmin(tester);
      expect(find.text(l10n.deletionEmptyTitle), findsOneWidget);
    });

    testWidgets('a failing list shows the error state with retry', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.failNext(_listOp);
      await pumpUsersRoutes(tester, path: _path);
      await settleAdmin(tester);
      expect(find.text(l10n.usersErrorTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.usersRetry));
      expect(find.text(l10n.usersErrorTitle), findsNothing);
      expect(find.byType(KezinTable<AccountDeletion>), findsOneWidget);
      expect(
        find.text(l10n.deletionUserRef(_jobs.first.userRef)),
        findsOneWidget,
      );
    });

    testWidgets('a failed reload keeps the rows', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      FakeCallControl.instance.failNext(_listOp);
      await tapAndSettle(tester, buttonLabelled(l10n.usersRefresh));
      expect(find.text(l10n.usersErrorTitle), findsNothing);
      expect(
        find.text(l10n.deletionUserRef(_jobs.first.userRef)),
        findsOneWidget,
      );
    });

    testWidgets('a 403 from the server is the not-available state', (
      tester,
    ) async {
      await startUsersEnvironment(AdminStaffRole.support);
      FakeCallControl.instance.failNext(
        _listOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await pumpUsersRoutes(tester, path: _path);
      await settleAdmin(tester);
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
    });

    testWidgets('a row opens the profile of its user', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      final router = await _open(tester);
      await tapAndSettle(
        tester,
        find.text(l10n.deletionUserRef(_jobs.first.userRef)),
      );
      expect(router.openedPaths, [
        AdminUsersPaths.profileOf(FakeUserSeed.idOf(_jobs.first.number)),
      ]);
    });
  });

  group('layout', () {
    for (final locale in adminTestLocales) {
      testWidgets('lays out without overflow in ${locale.languageCode}', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        expect(find.byType(KezinTable<AccountDeletion>), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
    for (final locale in [ruLocale, const Locale('kk')]) {
      for (final role in [
        AdminStaffRole.superAdmin,
        AdminStaffRole.admin,
        AdminStaffRole.support,
      ]) {
        testWidgets(
          '${role.name} fits the narrowest shell (936 x 768) in '
          '${locale.languageCode}',
          (tester) async {
            await startUsersEnvironment(role);
            await pumpUsersRoutes(
              tester,
              path: _path,
              locale: locale,
              size: const Size(936, 768),
            );
            await settleAdmin(tester);
            expect(find.byType(KezinTable<AccountDeletion>), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
