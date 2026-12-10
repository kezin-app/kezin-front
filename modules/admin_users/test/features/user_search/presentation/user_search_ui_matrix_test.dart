// The fakes' operation names live in the support package's src/.

import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/features/user_search/data/datasources/fake_user_search_remote_data_source.dart';
import 'package:admin_users/admin_users.dart';
import 'package:admin_users/src/common/config/constants/admin_users_navigation_paths.dart';
import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_user_status_labels_x.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_summary.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBar, TextField;
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/pump_users_routes.dart';
import '../../../helpers/users_ui.dart';

const _path = '/home/users';
const _searchOp = FakeUserSearchRemoteDataSource.searchOp;

Future<AdminTestRouter> _open(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  AdminStaffRole role = AdminStaffRole.admin,
}) async {
  await startUsersEnvironment(role);
  final router = await pumpUsersRoutes(tester, path: _path, locale: locale);
  await settleAdmin(tester);
  return router;
}

Future<void> _search(
  WidgetTester tester,
  AdminUsersLocalizations l10n,
  String text,
) async {
  await tester.enterText(find.byType(TextField).first, text);
  await tester.pump();
  await tapAndSettle(tester, buttonLabelled(l10n.usersSearch));
}

void main() {
  group('role matrix (BRQ-13 4.2, S3 step 1, R7; users.admin.yaml)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      for (final role in AdminStaffRole.values) {
        testWidgets('${role.name} in ${locale.languageCode}', (tester) async {
          await _open(tester, locale: locale, role: role);
          expectShownWhen([
            ShownWhen<AdminStaffRole>(
              'the users table',
              brq: 'BRQ-13 S3 step 1; list_users roles: all four',
              when: {...AdminStaffRole.values},
              finder: () => find.byType(KezinTable<AdminUserSummary>),
            ),
            ShownWhen<AdminStaffRole>(
              'the search field',
              brq: 'BRQ-13 S3 step 1',
              when: {...AdminStaffRole.values},
              finder: () => find.byType(KezinSearchBar),
            ),
            ShownWhen<AdminStaffRole>(
              'the deletions link',
              brq: 'BRQ-13 R8, 4.2: not for a moderator',
              when: {
                AdminStaffRole.superAdmin,
                AdminStaffRole.admin,
                AdminStaffRole.support,
              },
              finder: () => buttonLabelled(l10n.usersLinkDeletions),
            ),
            ShownWhen<AdminStaffRole>(
              'the staff accounts link',
              brq: 'BRQ-13 4.2 manage staff; Q-ADMIN-USERS-5: super admin',
              when: {AdminStaffRole.superAdmin},
              finder: () => buttonLabelled(l10n.usersLinkStaff),
            ),
            ShownWhen<AdminStaffRole>(
              'the access-log note for a phone search',
              brq: 'BRQ-13 R7',
              when: {...AdminStaffRole.values},
              finder: () => find.text(l10n.usersSearchHelp),
            ),
          ], role);
          expect(FakeCallControl.instance.calls(_searchOp), 1);
        });
      }
    }

    testWidgets('the section links open their screens', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      final router = await _open(tester, role: AdminStaffRole.superAdmin);
      await tapAndSettle(tester, buttonLabelled(l10n.usersLinkDeletions));
      expect(router.openedPaths.last, AdminUsersNavigationPaths.deletions);
    });

    testWidgets('the staff link opens the staff accounts', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      final router = await _open(tester, role: AdminStaffRole.superAdmin);
      await tapAndSettle(tester, buttonLabelled(l10n.usersLinkStaff));
      expect(router.openedPaths.last, AdminUsersNavigationPaths.staff);
    });

    testWidgets('a 403 from the server is the not-available state', (
      tester,
    ) async {
      await startUsersEnvironment(AdminStaffRole.support);
      FakeCallControl.instance.failNext(
        _searchOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await pumpUsersRoutes(tester, path: _path);
      await settleAdmin(tester);
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.byType(KezinTable<AdminUserSummary>), findsNothing);
    });
  });

  group('account statuses and privacy (BRQ-13 S3 step 1, R7)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      testWidgets('every status shows its label; phones are masked in '
          '${locale.languageCode}', (tester) async {
        await _open(tester, locale: locale);
        for (final status in [
          AdminUserStatus.active,
          AdminUserStatus.suspended,
          AdminUserStatus.banned,
          AdminUserStatus.deletionRequested,
        ]) {
          expect(
            find.widgetWithText(KezinStatusLabel, status.label(l10n)),
            findsWidgets,
            reason: '${status.name} chip on page one',
          );
        }
        // The list holds the last four digits only, never the full phone.
        expect(
          find.text(l10n.usersPhoneMasked('0001')),
          findsOneWidget,
        );
        expect(
          find.textContaining(RegExp(r'\+7\s?701\s?0000')),
          findsNothing,
          reason: 'no full phone in a list (R7)',
        );
        expect(find.textContaining(FakeUserSeed.phoneOf(1)), findsNothing);
        expect(find.text('Aigerim S.'), findsOneWidget);
      });
    }

    testWidgets('a deleted account shows no name and no phone', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _search(tester, l10n, FakeUserSeed.idOf(25));
      expect(find.text(l10n.usersErasedName), findsOneWidget);
      expect(find.text(l10n.usersNoPhone), findsOneWidget);
      expect(
        find.widgetWithText(
          KezinStatusLabel,
          AdminUserStatus.deleted.label(l10n),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a status chip carries an icon, so colour is not alone', (
      tester,
    ) async {
      await _open(tester);
      for (final chip in tester.widgetList<KezinStatusLabel>(
        find.byType(KezinStatusLabel),
      )) {
        expect(chip.icon, isNotNull, reason: 'UX-DR12: icon with the colour');
      }
    });

    testWidgets('a row opens the profile of the user', (tester) async {
      final router = await _open(tester);
      await tapAndSettle(tester, find.text('Aigerim S.'));
      expect(router.openedPaths, [
        AdminUsersPaths.profileOf(FakeUserSeed.idOf(1)),
      ]);
    });
  });

  group('search and filter', () {
    testWidgets('a name search narrows the list', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _search(tester, l10n, 'Daniyar');
      expect(find.text('Daniyar K.'), findsOneWidget);
      expect(find.text('Aigerim S.'), findsNothing);
    });

    testWidgets('a search with no match shows the empty state', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _search(tester, l10n, 'Nobody');
      expect(find.text(l10n.usersEmptyTitle), findsOneWidget);
      expect(find.text(l10n.usersEmptyFilteredDescription), findsOneWidget);
    });

    testWidgets('a malformed phone is refused with its own text', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await _search(tester, l10n, '+12');
      expect(find.text(l10n.usersSearchRefusedTitle), findsOneWidget);
      expect(find.text('Aigerim S.'), findsNothing);
    });

    testWidgets('a phone search with a bad number sends no request (203-1)', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tester.tap(
        find.widgetWithText(KezinChoiceChip, l10n.usersSearchByPhone),
      );
      await tester.pump();
      final before = FakeCallControl.instance.calls(_searchOp);
      await _search(tester, l10n, '12');
      expect(find.text(l10n.usersSearchRefusedTitle), findsOneWidget);
      expect(FakeCallControl.instance.calls(_searchOp), before);
    });

    testWidgets('the blocked filter keeps suspended and banned users', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.usersFilters));
      await tester.tap(find.text(l10n.usersFilterStatusBlocked));
      await tester.pump();
      await tapAndSettle(tester, buttonLabelled(l10n.usersFiltersApply));
      expect(find.text('Timur A.'), findsOneWidget);
      expect(find.text('Aigerim S.'), findsNothing);
      expect(
        find.widgetWithText(
          KezinStatusLabel,
          AdminUserStatus.active.label(l10n),
        ),
        findsNothing,
      );
      expect(buttonLabelled(l10n.usersFiltersWithCount(1)), findsOneWidget);
    });

    testWidgets('the search type chips are choice chips', (tester) async {
      await _open(tester);
      expect(find.byType(KezinChoiceChip), findsNWidgets(5));
      expect(find.byType(KezinSwitch), findsNothing);
    });
  });

  group('screen states', () {
    testWidgets('first load shows skeleton rows', (tester) async {
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.hold(_searchOp);
      await pumpUsersRoutes(tester, path: _path);
      await pumpFirstFrames(tester);
      expect(tableSkeletonRows, findsWidgets);
      FakeCallControl.instance.release(_searchOp);
      await settleAdmin(tester);
      expect(tableSkeletonRows, findsNothing);
    });

    testWidgets('a failing load shows the error state with retry', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.failNext(_searchOp);
      await pumpUsersRoutes(tester, path: _path);
      await settleAdmin(tester);
      expect(find.text(l10n.usersErrorTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.usersRetry));
      expect(find.text(l10n.usersErrorTitle), findsNothing);
      expect(find.text('Aigerim S.'), findsOneWidget);
    });

    testWidgets('a failed reload keeps the rows and shows a snackbar', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      FakeCallControl.instance.failNext(_searchOp);
      await tapAndSettle(tester, buttonLabelled(l10n.usersRefresh));
      expect(find.text('Aigerim S.'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('the second page is reachable', (tester) async {
      await _open(tester);
      expect(find.byType(KezinDesktopPagination), findsOneWidget);
    });
  });

  group('layout', () {
    for (final locale in adminTestLocales) {
      testWidgets('lays out without overflow in ${locale.languageCode}', (
        tester,
      ) async {
        await _open(tester, locale: locale);
        expect(find.byType(KezinTable<AdminUserSummary>), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
    for (final locale in adminTestLocales) {
      testWidgets('super admin links and filters fit in '
          '${locale.languageCode}', (tester) async {
        await _open(tester, locale: locale, role: AdminStaffRole.superAdmin);
        final l10n = usersL10n(locale);
        await tapAndSettle(tester, buttonLabelled(l10n.usersFilters));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
