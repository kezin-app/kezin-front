// The fakes' operation names live in the support package's src/.

import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_commercial_badge_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_legal_hold_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_profile_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_tab_remote_data_source.dart';
import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_user_status_labels_x.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/pump_users_routes.dart';
import '../../../helpers/users_ui.dart';

typedef _Hold = FakeLegalHoldRemoteDataSource;
typedef _Badge = FakeCommercialBadgeRemoteDataSource;
typedef _Get = FakeUserProfileRemoteDataSource;
typedef _Tab = FakeUserTabRemoteDataSource;

String _pathOf(int user, {String? caseId}) =>
    '/home/users/profile/${FakeUserSeed.idOf(user)}'
    '${caseId == null ? '' : '?caseId=$caseId'}';

/// Opens a profile: through the access-reason step, or from a case.
Future<AdminTestRouter> _open(
  WidgetTester tester, {
  int user = 1,
  AdminStaffRole role = AdminStaffRole.admin,
  UserAccessReason? reason = UserAccessReason.userSupport,
  String? caseId,
  Locale locale = const Locale('en'),
}) async {
  await startUsersEnvironment(role);
  final router = await pumpUsersRoutes(
    tester,
    path: _pathOf(user, caseId: caseId),
    locale: locale,
    navigate: false,
  );
  await settleAdmin(tester);
  if (caseId == null && reason != null) {
    final l10n = usersL10n(locale);
    await tester.tap(
      find.widgetWithText(KezinChoiceChip, reason.label(l10n)),
    );
    await tester.pump();
    await tapAndSettle(tester, buttonLabelled(l10n.profileReasonOpen));
  }
  return router;
}

/// One privacy view (BRQ-13 R7, AC8, Q-ADMIN-USERS-3) and what it shows.
class _View {
  const _View(this.name, this.role, this.level, {this.caseId});

  final String name;
  final AdminStaffRole role;
  final UserPrivacyLevel level;
  final String? caseId;
}

const _views = [
  _View('super admin', AdminStaffRole.superAdmin, UserPrivacyLevel.full),
  _View('admin', AdminStaffRole.admin, UserPrivacyLevel.full),
  _View(
    'moderator with a case',
    AdminStaffRole.moderator,
    UserPrivacyLevel.caseLinked,
    caseId: 'case-1',
  ),
  _View('moderator', AdminStaffRole.moderator, UserPrivacyLevel.basic),
  _View('support', AdminStaffRole.support, UserPrivacyLevel.basic),
];

void main() {
  group('privacy views per role (BRQ-13 4.2, R7, AC8, Q-ADMIN-USERS-3)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      for (final view in _views) {
        testWidgets('${view.name} in ${locale.languageCode}', (tester) async {
          await _open(
            tester,
            role: view.role,
            caseId: view.caseId,
            locale: locale,
          );
          final full = {UserPrivacyLevel.full};
          final withConsents = {
            UserPrivacyLevel.full,
            UserPrivacyLevel.caseLinked,
          };
          expectShownWhen([
            ShownWhen<UserPrivacyLevel>(
              'the full phone',
              brq: 'BRQ-13 R7: full phone Admin only',
              when: full,
              finder: () => find.text(FakeUserSeed.phoneOf(1)),
            ),
            ShownWhen<UserPrivacyLevel>(
              'the masked phone',
              brq: 'BRQ-13 R7, Q-ADMIN-USERS-3',
              when: {
                UserPrivacyLevel.caseLinked,
                UserPrivacyLevel.basic,
              },
              finder: () => find.text(l10n.usersPhoneMasked('0001')),
            ),
            ShownWhen<UserPrivacyLevel>(
              'the consents section',
              brq: 'BRQ-13 4.2 Moderator: consents only with a case link',
              when: withConsents,
              finder: () => find.text(l10n.profileSectionConsents),
            ),
            ShownWhen<UserPrivacyLevel>(
              'the full-view note',
              brq: 'BRQ-13 R7',
              when: full,
              finder: () => find.text(l10n.profileLevelFull),
            ),
            ShownWhen<UserPrivacyLevel>(
              'the case-linked note',
              brq: 'Q-ADMIN-USERS-3',
              when: {UserPrivacyLevel.caseLinked},
              finder: () => find.text(l10n.profileLevelCaseLinked),
            ),
            ShownWhen<UserPrivacyLevel>(
              'the basic note',
              brq: 'BRQ-13 R7',
              when: {UserPrivacyLevel.basic},
              finder: () => find.text(l10n.profileLevelBasic),
            ),
          ], view.level);
        });
      }
    }
  });

  group('actions per role (BRQ-13 4.2, A11; users.admin.yaml)', () {
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      for (final role in AdminStaffRole.values) {
        testWidgets('${role.name} in ${locale.languageCode}', (tester) async {
          await _open(
            tester,
            role: role,
            user: 7,
            reason: UserAccessReason.dataSubjectRequest,
            locale: locale,
          );
          const actors = {
            AdminStaffRole.superAdmin,
            AdminStaffRole.admin,
            AdminStaffRole.moderator,
          };
          expectShownWhen([
            ShownWhen<AdminStaffRole>(
              'the apply-action button',
              brq: 'BRQ-13 4.2 Support: cannot apply any action',
              when: actors,
              finder: () => buttonLabelled(l10n.profileApplyAction),
            ),
            ShownWhen<AdminStaffRole>(
              'the place-hold button',
              brq: 'BRQ-13 A11; create_legal_hold roles',
              when: actors,
              finder: () => buttonLabelled(l10n.profileHoldPlace),
            ),
            ShownWhen<AdminStaffRole>(
              'the release-hold button',
              brq: 'BRQ-13 A11; release_legal_hold roles',
              when: actors,
              finder: () => buttonNamed(
                l10n.profileHoldReleaseSemantics('Authority request'),
              ),
            ),
            ShownWhen<AdminStaffRole>(
              'the commercial badge button',
              brq: 'BRQ-02 S7; set_commercial_badge roles',
              when: actors,
              finder: () => buttonLabelled(l10n.profileCommercialSet),
            ),
            ShownWhen<AdminStaffRole>(
              'the data-requests button (reason: data-subject request)',
              brq: 'BRQ-13 S3, 4.2: not for a moderator',
              when: {
                AdminStaffRole.superAdmin,
                AdminStaffRole.admin,
                AdminStaffRole.support,
              },
              finder: () => buttonLabelled(l10n.profileDataRequests),
            ),
            ShownWhen<AdminStaffRole>(
              'the legal holds section',
              brq: 'BRQ-13 A11: every role reads',
              when: {...AdminStaffRole.values},
              finder: () => find.text(l10n.profileSectionHolds),
            ),
            ShownWhen<AdminStaffRole>(
              'the commercial badge section',
              brq: 'BRQ-02 S7: every role reads',
              when: {...AdminStaffRole.values},
              finder: () => find.text(l10n.profileSectionCommercial),
            ),
          ], role);
        });
      }
    }

    testWidgets('the data-requests button needs the data-subject reason', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      expect(buttonLabelled(l10n.profileDataRequests), findsNothing);
    });

    testWidgets('from a case the action button is hidden (the case acts)', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, role: AdminStaffRole.moderator, caseId: 'case-1');
      expect(buttonLabelled(l10n.profileApplyAction), findsNothing);
      expect(buttonLabelled(l10n.profileHoldPlace), findsOneWidget);
    });

    testWidgets('the buttons open the moderation and data-request screens', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      final router = await _open(
        tester,
        reason: UserAccessReason.dataSubjectRequest,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.profileApplyAction));
      expect(
        router.openedPaths.last,
        AdminModerationPaths.userActionOf(FakeUserSeed.idOf(1)),
      );
    });

    testWidgets('the data-requests button opens its screen', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      final router = await _open(
        tester,
        reason: UserAccessReason.dataSubjectRequest,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.profileDataRequests));
      expect(router.openedPaths.last, contains('data-requests'));
    });
  });

  group('access reason step (BRQ-13 R7)', () {
    testWidgets('nothing is requested until a reason is chosen', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, reason: null);
      expect(FakeCallControl.instance.calls(_Get.getOp), 0);
      final open = tester.widget<KezinButton>(
        buttonLabelled(l10n.profileReasonOpen),
      );
      expect(open.onPressed, isNull);
      for (final reason in UserAccessReason.values) {
        expect(
          find.widgetWithText(KezinChoiceChip, reason.label(l10n)),
          findsOneWidget,
        );
      }
    });

    testWidgets('from a case nobody is asked', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, role: AdminStaffRole.moderator, caseId: 'case-1');
      expect(buttonLabelled(l10n.profileReasonOpen), findsNothing);
      expect(FakeCallControl.instance.calls(_Get.getOp), 1);
    });
  });

  group('account statuses (BRQ-13 S3 step 2, 4.6)', () {
    final cases = <({int user, AdminUserStatus status})>[
      (user: 1, status: AdminUserStatus.active),
      (user: 4, status: AdminUserStatus.suspended),
      (user: 7, status: AdminUserStatus.banned),
      (user: 10, status: AdminUserStatus.deletionRequested),
      (user: 25, status: AdminUserStatus.deleted),
    ];
    for (final locale in [const Locale('en'), ruLocale]) {
      final l10n = usersL10n(locale);
      for (final c in cases) {
        testWidgets('${c.status.name} in ${locale.languageCode}', (
          tester,
        ) async {
          await _open(tester, user: c.user, locale: locale);
          expect(
            find.widgetWithText(KezinStatusLabel, c.status.label(l10n)),
            findsOneWidget,
          );
          expect(
            find.text(c.status.label(l10n)),
            findsWidgets,
            reason: 'the head chip and the details fact',
          );
          if (c.status == AdminUserStatus.deleted) {
            expect(find.text(l10n.usersErasedName), findsOneWidget);
            expect(find.text(l10n.usersNoPhone), findsOneWidget);
          }
        });
      }
    }
  });

  group('legal holds (BRQ-13 A11, R6)', () {
    testWidgets('an active hold offers Release; a clean account none', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 7);
      expect(find.text(l10n.profileNoHolds), findsNothing);
      expect(find.textContaining(l10n.profileHoldActive), findsWidgets);
      expect(
        buttonNamed(l10n.profileHoldReleaseSemantics('Authority request')),
        findsOneWidget,
      );
    });

    testWidgets('a clean account says no holds', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      expect(find.text(l10n.profileNoHolds), findsOneWidget);
    });

    testWidgets('placing a hold lists it with its release button', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.profileHoldPlace));
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.profileHoldPlaceSubmit));
      expect(find.text(l10n.profileHoldPlaced), findsOneWidget);
      expect(find.text(l10n.profileNoHolds), findsNothing);
      expect(
        buttonNamed(
          l10n.profileHoldReleaseSemantics('Reviewed with the founder on file'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a released hold stays listed, without Release (R6)', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 7);
      await tapAndSettle(
        tester,
        buttonNamed(l10n.profileHoldReleaseSemantics('Authority request')),
      );
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.profileHoldReleaseSubmit));
      expect(find.text(l10n.profileHoldReleasedSnack), findsOneWidget);
      expect(find.textContaining('Authority request'), findsOneWidget);
      expect(
        buttonNamed(l10n.profileHoldReleaseSemantics('Authority request')),
        findsNothing,
        reason: 'nothing is edited or deleted; a released hold is history',
      );
      expect(find.text(l10n.profileNoHolds), findsNothing);
    });

    testWidgets('the hold reason field holds 500 characters at most', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.profileHoldPlace));
      await enterReason(tester, 'x' * 501);
      final field = tester.widget<TextField>(dialogFields.first);
      final length = (field.controller?.text ?? '').length;
      expect(length, lessThanOrEqualTo(500), reason: 'contract: 5 to 500');
    });

    testWidgets('cancel places nothing', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.profileHoldPlace));
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.dialogCancel));
      expect(FakeCallControl.instance.calls(_Hold.placeOp), 0);
      expect(find.text(l10n.profileNoHolds), findsOneWidget);
    });

    testWidgets('a short reason is refused without a request', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.profileHoldPlace));
      await enterReason(tester, 'no');
      await tapAndSettle(tester, dialogButton(l10n.profileHoldPlaceSubmit));
      expect(FakeCallControl.instance.calls(_Hold.placeOp), 0);
      expect(find.text(l10n.reasonError(500)), findsOneWidget);
    });
  });

  group('commercial badge states (BRQ-02 S7, A11)', () {
    testWidgets('not set offers Set; set by the user offers Clear', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      expectShownWhen([
        ShownWhen<bool>(
          'not-set text',
          brq: 'BRQ-02 S7',
          when: {false},
          finder: () => find.text(l10n.profileCommercialNotSet),
        ),
        ShownWhen<bool>(
          'Set button',
          brq: 'BRQ-02 S7',
          when: {false},
          finder: () => buttonLabelled(l10n.profileCommercialSet),
        ),
        ShownWhen<bool>(
          'Clear button',
          brq: 'BRQ-02 S7',
          when: {true},
          finder: () => buttonLabelled(l10n.profileCommercialClear),
        ),
      ], false);
    });

    testWidgets('set by the user (user 3)', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 3);
      expect(find.text(l10n.profileCommercialSetByUser), findsOneWidget);
      expect(buttonLabelled(l10n.profileCommercialClear), findsOneWidget);
      expect(buttonLabelled(l10n.profileCommercialSet), findsNothing);
    });

    testWidgets('a moderator sets the badge, then clears it', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, role: AdminStaffRole.moderator);
      await tapAndSettle(tester, buttonLabelled(l10n.profileCommercialSet));
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.profileCommercialSet));
      expect(find.text(l10n.profileCommercialWasSet), findsOneWidget);
      expect(
        find.text(l10n.profileCommercialSetByModerator),
        findsOneWidget,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.profileCommercialClear));
      await enterReason(tester);
      await tapAndSettle(tester, dialogButton(l10n.profileCommercialClear));
      expect(find.text(l10n.profileCommercialNotSet), findsOneWidget);
    });

    testWidgets('support reads the state and has no control', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 3, role: AdminStaffRole.support);
      expect(find.text(l10n.profileCommercialSetByUser), findsOneWidget);
      expect(buttonLabelled(l10n.profileCommercialClear), findsNothing);
      expect(buttonLabelled(l10n.profileCommercialSet), findsNothing);
    });

    testWidgets('cancel changes nothing', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      await tapAndSettle(tester, buttonLabelled(l10n.profileCommercialSet));
      await tapAndSettle(tester, dialogButton(l10n.dialogCancel));
      expect(FakeCallControl.instance.calls(_Badge.setOp), 0);
      expect(find.text(l10n.profileCommercialNotSet), findsOneWidget);
    });
  });

  group('tabs (BRQ-13 S3 step 2, R7)', () {
    testWidgets('five tabs; the first lists rows with no phone or link', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      for (final group in UserProfileTabGroup.values) {
        expect(find.text(group.label(l10n)), findsOneWidget);
      }
      expect(find.byType(KezinTabs), findsOneWidget);
      final rows = find.byType(KezinTable<UserTabRow>);
      expect(rows, findsOneWidget);
      expect(
        find.descendant(
          of: rows,
          matching: find.textContaining(RegExp(r'\+7\d{5,}|http')),
        ),
        findsNothing,
        reason: 'rows hold no phone and no profile link (R7)',
      );
    });

    testWidgets('a user without rows shows the empty tab', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester, user: 2);
      expect(find.text(l10n.profileTabEmptyTitle), findsOneWidget);
    });

    testWidgets('a failing tab shows its error with retry', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.failNext(_Tab.loadOp);
      await pumpUsersRoutes(tester, path: _pathOf(1));
      await settleAdmin(tester);
      await tester.tap(
        find.widgetWithText(
          KezinChoiceChip,
          UserAccessReason.userSupport.label(l10n),
        ),
      );
      await tester.pump();
      await tapAndSettle(tester, buttonLabelled(l10n.profileReasonOpen));
      expect(find.text(l10n.profileTabErrorTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.profileRetry));
      expect(find.text(l10n.profileTabErrorTitle), findsNothing);
    });

    testWidgets('a forbidden tab says it is not available for the role', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.support);
      FakeCallControl.instance.failNext(
        _Tab.loadOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await pumpUsersRoutes(tester, path: _pathOf(1));
      await settleAdmin(tester);
      await tester.tap(
        find.widgetWithText(
          KezinChoiceChip,
          UserAccessReason.userSupport.label(l10n),
        ),
      );
      await tester.pump();
      await tapAndSettle(tester, buttonLabelled(l10n.profileReasonOpen));
      expect(find.text(l10n.profileTabForbiddenTitle), findsOneWidget);
      expect(buttonLabelled(l10n.profileRetry), findsNothing);
    });
  });

  group('screen states', () {
    testWidgets('first load shows a progress indicator', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.hold(_Get.getOp);
      await pumpUsersRoutes(tester, path: _pathOf(1, caseId: 'case-1'));
      await pumpFirstFrames(tester);
      expect(find.byType(KezinProgress), findsOneWidget);
      FakeCallControl.instance.release(_Get.getOp);
      await settleAdmin(tester);
      expect(find.text(l10n.profileSectionHolds), findsOneWidget);
    });

    testWidgets('the reason step has a way back and reads no profile', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      await pumpUsersRoutes(tester, path: _pathOf(1));
      await settleAdmin(tester);
      expect(find.text(l10n.profileReasonTitle), findsOneWidget);
      await tapAndSettle(tester, find.text(l10n.profileBack));
      expect(find.text(l10n.profileReasonTitle), findsNothing);
      expect(FakeCallControl.instance.calls(_Get.getOp), 0);
    });

    testWidgets('an unknown user is the not-found state with Back', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      await pumpUsersRoutes(
        tester,
        path:
            '/home/users/profile/00000000-0000-4000-8000-0000000000ff?caseId=c',
      );
      await settleAdmin(tester);
      expect(find.text(l10n.profileNotFoundTitle), findsOneWidget);
      expect(buttonLabelled(l10n.profileBack), findsOneWidget);
    });

    testWidgets('a case that does not involve the user is its own state', (
      tester,
    ) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(
        tester,
        role: AdminStaffRole.moderator,
        caseId: _Get.unlinkedCaseId,
      );
      expect(find.text(l10n.profileCaseLinkInvalidTitle), findsOneWidget);
    });

    testWidgets('a failing profile shows the error with retry', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await startUsersEnvironment(AdminStaffRole.admin);
      FakeCallControl.instance.failNext(_Get.getOp);
      await pumpUsersRoutes(tester, path: _pathOf(1, caseId: 'case-1'));
      await settleAdmin(tester);
      expect(find.text(l10n.profileErrorTitle), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.profileRetry));
      expect(find.text(l10n.profileSectionHolds), findsOneWidget);
    });

    testWidgets('a 403 is the not-available state', (tester) async {
      await startUsersEnvironment(AdminStaffRole.support);
      FakeCallControl.instance.failNext(
        _Get.getOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await pumpUsersRoutes(tester, path: _pathOf(1, caseId: 'case-1'));
      await settleAdmin(tester);
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
    });

    testWidgets('a failed refresh keeps the profile', (tester) async {
      final l10n = usersL10n(const Locale('en'));
      await _open(tester);
      FakeCallControl.instance.failNext(_Get.getOp);
      await tapAndSettle(tester, buttonLabelled(l10n.profileRefresh));
      expect(find.text(l10n.profileSectionHolds), findsOneWidget);
      expect(find.text(l10n.profileErrorTitle), findsNothing);
    });
  });

  group('loading on the button that started the action', () {
    for (final failing in [false, true]) {
      final failWith = failing
          ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
          : null;
      final outcome = failing ? 'failure' : 'success';
      testWidgets('place hold dialog button, $outcome', (tester) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester);
        await tapAndSettle(tester, buttonLabelled(l10n.profileHoldPlace));
        await enterReason(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.profileHoldPlaceSubmit),
          operation: _Hold.placeOp,
          failWith: failWith,
        );
      });
      testWidgets('release hold dialog button, $outcome', (tester) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester, user: 7);
        await tapAndSettle(
          tester,
          buttonNamed(l10n.profileHoldReleaseSemantics('Authority request')),
        );
        await enterReason(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.profileHoldReleaseSubmit),
          operation: _Hold.releaseOp,
          failWith: failWith,
        );
      });
      testWidgets('set badge dialog button, $outcome', (tester) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester);
        await tapAndSettle(tester, buttonLabelled(l10n.profileCommercialSet));
        await enterReason(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.profileCommercialSet),
          operation: _Badge.setOp,
          failWith: failWith,
        );
      });
      testWidgets('clear badge dialog button, $outcome', (tester) async {
        final l10n = usersL10n(const Locale('en'));
        await _open(tester, user: 3);
        await tapAndSettle(tester, buttonLabelled(l10n.profileCommercialClear));
        await enterReason(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: dialogButton(l10n.profileCommercialClear),
          operation: _Badge.setOp,
          failWith: failWith,
        );
      });
    }
  });

  group('layout', () {
    for (final locale in adminTestLocales) {
      for (final role in [AdminStaffRole.admin, AdminStaffRole.support]) {
        testWidgets('${role.name} lays out without overflow in '
            '${locale.languageCode}', (tester) async {
          await _open(
            tester,
            user: 7,
            role: role,
            reason: UserAccessReason.dataSubjectRequest,
            locale: locale,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
