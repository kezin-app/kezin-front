import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:admin_test_support/src/admin_moderation/common/data/fakes/fake_case_seeding.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../support/case_ui_support.dart';

class _Row {
  const _Row(
    this.type,
    this.status,
    this.shownType,
    this.shownStatus, {
    required this.restorable,
    this.rejected = false,
  });

  final AdminReportActionType type;
  final AdminReportActionStatus status;
  final CaseActionType shownType;
  final CaseActionStatus shownStatus;

  /// Whether "Restore" is offered for the action (BRQ-13 A10, A5, A18).
  final bool restorable;
  final bool rejected;
}

const _active = AdminReportActionStatus.active;
const _scheduled = AdminReportActionStatus.scheduled;
const _ended = AdminReportActionStatus.ended;
const _reverted = AdminReportActionStatus.reverted;

/// The moderation action states of BRQ-13 (S2 step 4, A5, A10, A18) and which
/// of them offer Restore. A restore reverts a measure in effect or one that
/// is scheduled; a warning, a restore, an event decision and a lifted
/// decision are not reverted, and an action the owner module did not apply
/// is not either.
const _rows = [
  _Row(
    AdminReportActionType.hideContent,
    _active,
    CaseActionType.hideContent,
    CaseActionStatus.active,
    restorable: true,
  ),
  _Row(
    AdminReportActionType.hideContent,
    _ended,
    CaseActionType.hideContent,
    CaseActionStatus.ended,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.hideContent,
    _reverted,
    CaseActionType.hideContent,
    CaseActionStatus.reverted,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.ban,
    _scheduled,
    CaseActionType.ban,
    CaseActionStatus.scheduled,
    restorable: true,
  ),
  _Row(
    AdminReportActionType.ban,
    _active,
    CaseActionType.ban,
    CaseActionStatus.active,
    restorable: true,
  ),
  _Row(
    AdminReportActionType.suspend,
    _active,
    CaseActionType.suspend,
    CaseActionStatus.active,
    restorable: true,
  ),
  _Row(
    AdminReportActionType.restrict,
    _active,
    CaseActionType.restrict,
    CaseActionStatus.active,
    restorable: true,
  ),
  _Row(
    AdminReportActionType.removeContent,
    _active,
    CaseActionType.removeContent,
    CaseActionStatus.active,
    restorable: true,
  ),
  _Row(
    AdminReportActionType.hideProfilePhoto,
    _active,
    CaseActionType.hideProfilePhoto,
    CaseActionStatus.active,
    restorable: true,
  ),
  _Row(
    AdminReportActionType.hideProfilePhoto,
    _reverted,
    CaseActionType.hideProfilePhoto,
    CaseActionStatus.reverted,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.warn,
    _active,
    CaseActionType.warn,
    CaseActionStatus.active,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.restore,
    _active,
    CaseActionType.restore,
    CaseActionStatus.active,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.approveEvent,
    _active,
    CaseActionType.approveEvent,
    CaseActionStatus.active,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.declineEvent,
    _active,
    CaseActionType.declineEvent,
    CaseActionStatus.active,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.liftAutomatedDecision,
    _active,
    CaseActionType.liftAutomatedDecision,
    CaseActionStatus.active,
    restorable: false,
  ),
  _Row(
    AdminReportActionType.hideContent,
    _active,
    CaseActionType.hideContent,
    CaseActionStatus.active,
    restorable: false,
    rejected: true,
  ),
];

String _offers(_Row row, AdminStaffRole role) =>
    row.restorable && actingRoles.contains(role) ? 'offers' : 'does not offer';

void main() {
  for (final row in _rows) {
    final name =
        '${row.type.name} ${row.status.name}'
        '${row.rejected ? ' (not applied: the target changed)' : ''}';
    for (final role in allRoles) {
      testWidgets(
        'a $name action is a record and '
        '${_offers(row, role)} '
        'Restore to ${role.name}',
        (tester) async {
          await startAs(role);
          FakeCaseSeeding.action(
            Seeding.actions,
            SeededCase.report,
            type: row.type,
            status: row.status,
            targetId: 'fake-target-${SeededCase.report}',
            rejectedAt: row.rejected ? DateTime.now() : null,
          );
          await openCase(tester, SeededCase.report);
          final l10n = l10nOf(const Locale('en'));
          expect(
            find.textContaining(
              l10n.caseActionLine(
                row.shownType.label(l10n),
                row.shownStatus.label(l10n),
              ),
            ),
            findsOneWidget,
            reason: 'the action shows as a record with its state',
          );
          expect(
            buttonLabelled(l10n.caseActionRestoreButton),
            row.restorable && actingRoles.contains(role)
                ? findsOneWidget
                : findsNothing,
          );
          // R6: a log entry has no edit and no delete.
          expect(find.text('Edit'), findsNothing);
          expect(find.text('Delete'), findsNothing);
        },
      );
    }
  }

  testWidgets('no action offers Restore on a closed case', (tester) async {
    await startAs(AdminStaffRole.moderator);
    FakeCaseSeeding.action(
      Seeding.actions,
      SeededCase.report,
      type: AdminReportActionType.hideContent,
      status: _active,
      targetId: 'fake-target-${SeededCase.report}',
    );
    FakeCaseSeeding.status(
      Seeding.triage,
      SeededCase.report,
      AdminReportCaseStatus.closed,
    );
    await openCase(tester, SeededCase.report);
    expect(
      buttonLabelled(l10nOf(const Locale('en')).caseActionRestoreButton),
      findsNothing,
    );
  });

  testWidgets('the age check of a running suspension replaces Restore', (
    tester,
  ) async {
    await startAs(AdminStaffRole.admin);
    await openCase(tester, SeededCase.agePending);
    final l10n = l10nOf(const Locale('en'));
    expect(buttonLabelled(l10n.caseAgeCheckButton), findsOneWidget);
    expect(buttonLabelled(l10n.caseActionRestoreButton), findsNothing);
  });
}
