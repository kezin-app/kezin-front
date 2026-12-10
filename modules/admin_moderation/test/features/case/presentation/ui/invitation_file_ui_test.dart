import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/invitation_file_labels_x.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/case/data/datasources/fake_invitation_file_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../support/case_ui_support.dart';

final _l10n = l10nOf(const Locale('en'));
const _fail = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

class _State {
  const _State(this.name, this.groupId, this.forced);

  final String name;
  final String groupId;
  final AdminReportInvitationFileResponseStatus? forced;
}

const _states = [
  _State('open', 'file-1', null),
  _State('open with the automatic cooldown', 'file-2', null),
  _State(
    'decided',
    'file-1',
    AdminReportInvitationFileResponseStatus.decided,
  ),
  _State(
    'replied',
    'file-1',
    AdminReportInvitationFileResponseStatus.replied,
  ),
  _State(
    'closed',
    'file-1',
    AdminReportInvitationFileResponseStatus.closed,
  ),
];

Set<String> _only(List<String> names) => names.toSet();

/// What each state of an invitation file shows (BRQ-13 S9, A24, A25, 4.6).
List<ShownWhen<String>> _rules(AdminModerationLocalizations l10n) => [
  ShownWhen(
    'the sender and the reports',
    brq: 'BRQ-13 S9 step 2',
    when: {for (final s in _states) s.name},
    finder: () => find.text(l10n.inviteFileSectionOverview),
  ),
  ShownWhen(
    'Decide file',
    brq: 'BRQ-13 S9 step 3 (one decision while the file is open)',
    when: _only(['open', 'open with the automatic cooldown']),
    finder: () => buttonLabelled(l10n.inviteFileDecideButton),
  ),
  ShownWhen(
    'the automatic cooldown notice',
    brq: 'BRQ-13 A25, AC21',
    when: _only(['open with the automatic cooldown']),
    finder: () => find.text(l10n.inviteFileAutomatedTitle),
  ),
  ShownWhen(
    'the "file is decided" notice',
    brq: 'BRQ-13 A24, 4.6',
    when: _only(['decided', 'replied', 'closed']),
    finder: () => find.text(l10n.inviteFileDecisionDecided),
  ),
];

void _applyForced(_State state) {
  final forced = state.forced;
  if (forced != null) Seeding.files.forceStatus(state.groupId, forced);
}

void main() {
  for (final locale in const [Locale('en'), Locale('ru')]) {
    final l10n = l10nOf(locale);
    for (final state in _states) {
      testWidgets(
        'a ${state.name} file shows the moderator what it allows '
        '(${locale.languageCode})',
        (tester) async {
          await startAs(AdminStaffRole.moderator);
          _applyForced(state);
          await openFile(tester, state.groupId, locale: locale);
          expectShownWhen(_rules(l10n), state.name);
        },
      );
    }
    for (final role in allRoles) {
      testWidgets(
        'an open file shows ${role.name} its decision control or the '
        'read-only notice (${locale.languageCode})',
        (tester) async {
          await startAs(role);
          await openFile(tester, 'file-1', locale: locale);
          final acts = actingRoles.contains(role);
          expect(
            buttonLabelled(l10n.inviteFileDecideButton),
            acts ? findsOneWidget : findsNothing,
          );
          expect(
            find.text(l10n.inviteFileDecisionReadOnly),
            acts ? findsNothing : findsOneWidget,
          );
          expect(find.text(l10n.inviteFileHeading('Marat')), findsOneWidget);
          expect(
            buttonLabelled(l10n.inviteFileOpenProfile),
            findsOneWidget,
          );
          expect(buttonLabelled(l10n.caseRefresh), findsOneWidget);
        },
      );
    }
  }

  for (final role in allRoles) {
    testWidgets('a 403 on the file shows ${role.name} the not-available '
        'state', (tester) async {
      await startAs(role);
      FakeCallControl.instance.failNext(
        FakeInvitationFileRemoteDataSource.getOp,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await openFile(tester, 'file-1');
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.text(_l10n.inviteFileSectionOverview), findsNothing);
    });
  }

  testWidgets('a missing file says so', (tester) async {
    await startAs(AdminStaffRole.moderator);
    await openFile(tester, 'file-missing');
    expect(find.text(_l10n.inviteFileNotFoundTitle), findsOneWidget);
  });

  testWidgets('an error shows Retry and Retry loads the file', (tester) async {
    await startAs(AdminStaffRole.moderator);
    FakeCallControl.instance.failNext(FakeInvitationFileRemoteDataSource.getOp);
    await openFile(tester, 'file-1');
    expect(find.text(_l10n.caseErrorTitle), findsOneWidget);
    await tester.tap(buttonLabelled(_l10n.caseRetry));
    await settleAdmin(tester);
    expect(find.text(_l10n.inviteFileHeading('Marat')), findsOneWidget);
  });

  for (final failing in [false, true]) {
    final suffix = failing ? ' failing' : '';
    testWidgets('Refresh$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openFile(tester, 'file-1');
      await expectLoads(
        tester,
        button: buttonLabelled(_l10n.caseRefresh),
        operation: FakeInvitationFileRemoteDataSource.getOp,
        failWith: failing ? _fail : null,
      );
    });

    testWidgets('Send decision$suffix loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openFile(tester, 'file-1', size: tallContent);
      await tester.tap(buttonLabelled(_l10n.inviteFileDecideButton));
      await settleAdmin(tester);
      await tester.tap(
        find.descendant(
          of: openDialog(),
          matching: find.text(InvitationFileDecision.noViolation.label(_l10n)),
        ),
      );
      await tester.pump();
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'No violation found',
      );
      await expectLoads(
        tester,
        button: dialogButton(_l10n.inviteFileSubmit),
        operation: FakeInvitationFileRemoteDataSource.resolveOp,
        failWith: failing ? _fail : null,
      );
    });
  }

  group('the decision dialog', () {
    Future<void> openDecision(WidgetTester tester, {String id = 'file-1'}) async {
      await openFile(tester, id, size: tallContent);
      await tester.tap(buttonLabelled(_l10n.inviteFileDecideButton));
      await settleAdmin(tester);
    }

    Future<void> pick(WidgetTester tester, InvitationFileDecision d) async {
      await tester.tap(
        find.descendant(
          of: openDialog(),
          matching: find.text(d.label(_l10n)),
        ),
      );
      await tester.pump();
    }

    testWidgets('Send decision stays off until a decision is chosen', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openDecision(tester);
      expect(isDisabled(tester, dialogButton(_l10n.inviteFileSubmit)), isTrue);
    });

    testWidgets('"No violation" asks for a template only: no rule, reason or '
        'days', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openDecision(tester);
      await pick(tester, InvitationFileDecision.noViolation);
      expect(selectField(_l10n.caseActionRuleLabel), findsNothing);
      expect(find.text(_l10n.inviteFileDaysLabel), findsNothing);
      await tester.tap(dialogButton(_l10n.inviteFileSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.inviteFileErrorTemplate), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeInvitationFileRemoteDataSource.resolveOp,
        ),
        0,
      );
    });

    testWidgets('a warning needs rule, reason and template: nothing is sent '
        'without them', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openDecision(tester);
      await pick(tester, InvitationFileDecision.warning);
      await tester.tap(dialogButton(_l10n.inviteFileSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.caseActionErrorRule), findsOneWidget);
      expect(find.text(_l10n.caseActionErrorReason), findsOneWidget);
      expect(find.text(_l10n.inviteFileErrorTemplate), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeInvitationFileRemoteDataSource.resolveOp,
        ),
        0,
      );
    });

    testWidgets('a cooldown asks for 7 to 30 days', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openDecision(tester);
      await pick(tester, InvitationFileDecision.invitationCooldown);
      expect(find.text(_l10n.inviteFileDaysLabel), findsOneWidget);
      await tester.tap(dialogButton(_l10n.inviteFileSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.inviteFileErrorDays), findsOneWidget);
    });

    testWidgets('with the automatic cooldown in effect the cooldown asks for '
        'no days and says it confirms it', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openDecision(tester, id: 'file-2');
      await pick(tester, InvitationFileDecision.invitationCooldown);
      expect(find.text(_l10n.inviteFileDaysLabel), findsNothing);
      expect(find.text(_l10n.inviteFileConfirmAutomated), findsOneWidget);
    });

    testWidgets('Cancel sends nothing and leaves the file open', (
      tester,
    ) async {
      await startAs(AdminStaffRole.moderator);
      await openDecision(tester);
      await pick(tester, InvitationFileDecision.warning);
      await tester.tap(dialogButton(_l10n.caseActionCancel));
      await settleAdmin(tester);
      expect(openDialog(), findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeInvitationFileRemoteDataSource.resolveOp,
        ),
        0,
      );
      expect(buttonLabelled(_l10n.inviteFileDecideButton), findsOneWidget);
    });

    testWidgets('a decision answers every reporter with a snackbar and the '
        'file shows decided', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openDecision(tester);
      await pick(tester, InvitationFileDecision.noViolation);
      await choose(
        tester,
        selectField(_l10n.caseReplyTemplateLabel),
        'No violation found',
      );
      await tester.tap(dialogButton(_l10n.inviteFileSubmit));
      await settleAdmin(tester);
      expect(find.text(_l10n.inviteFileDecidedSnackbar), findsOneWidget);
      expect(buttonLabelled(_l10n.inviteFileDecideButton), findsNothing);
      expect(find.text(_l10n.inviteFileDecisionDecided), findsOneWidget);
    });
  });

  group('the case group', () {
    for (final role in allRoles) {
      testWidgets('shows ${role.name} the member cases and the note', (
        tester,
      ) async {
        await startAs(role);
        await openGroup(tester, 'group-1');
        expect(find.text(_l10n.caseGroupNote), findsOneWidget);
        expect(find.text('C-2026-0460'), findsOneWidget);
        expect(find.text('C-2026-0463'), findsOneWidget);
        expect(buttonLabelled(_l10n.caseBack), findsOneWidget);
      });
    }

    testWidgets('a row opens its case', (tester) async {
      await startAs(AdminStaffRole.moderator);
      final router = await openGroup(tester, 'group-1');
      await tester.tap(find.text('C-2026-0460'));
      await settleAdmin(tester);
      expect(router.openedPaths, [AdminModerationPaths.caseOf('case-group-1-1')]);
    });

    testWidgets('a group with no member says so', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openGroup(tester, 'group-empty');
      expect(find.text(_l10n.caseGroupEmptyTitle), findsOneWidget);
    });

    testWidgets('an error shows Retry that loads the group', (tester) async {
      await startAs(AdminStaffRole.moderator);
      FakeCallControl.instance.failNext('moderation_case.list');
      await openGroup(tester, 'group-1');
      expect(find.text(_l10n.caseListErrorTitle), findsOneWidget);
      await tester.tap(buttonLabelled(_l10n.caseRetry));
      await settleAdmin(tester);
      expect(find.text('C-2026-0460'), findsOneWidget);
    });

    testWidgets('a 403 shows the not-available state', (tester) async {
      await startAs(AdminStaffRole.support);
      FakeCallControl.instance.failNext(
        'moderation_case.list',
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
      await openGroup(tester, 'group-1');
      expect(find.byType(AdminNotAvailableState), findsOneWidget);
    });

    testWidgets('Refresh loads on its button', (tester) async {
      await startAs(AdminStaffRole.moderator);
      await openGroup(tester, 'group-1');
      await expectLoads(
        tester,
        button: buttonLabelled(_l10n.caseRefresh),
        operation: 'moderation_case.list',
      );
    });
  });
}
