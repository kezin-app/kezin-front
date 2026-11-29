import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';

import 'queue_fixtures.dart';

const fileSender = CasePerson(
  userId: 'user-sender',
  displayName: 'Marat',
  isDeleted: false,
);

SenderCooldown cooldown({
  String id = 'cooldown-1',
  SenderCooldownSource source = SenderCooldownSource.automated,
  bool active = true,
}) => SenderCooldown(
  id: id,
  source: source,
  active: active,
  appliedAt: fixtureNow.subtract(const Duration(days: 1)),
  until: fixtureNow.add(const Duration(days: 6)),
);

/// An invitation file with three reports on day 0, 2 and 5; every part has
/// a default a test overrides.
InvitationFile invitationFile({
  InvitationFileStatus status = InvitationFileStatus.open,
  InvitationFileDecision? decision,
  List<SenderCooldown> cooldowns = const [],
  bool overdue = false,
}) => InvitationFile(
  groupId: 'file-1',
  status: status,
  decision: decision,
  sender: fileSender,
  openedAt: fixtureNow.subtract(const Duration(days: 5)),
  decidedAt: status == InvitationFileStatus.open ? null : fixtureNow,
  nearestDueAt: fixtureNow.add(const Duration(days: 15)),
  isOverdue: overdue,
  reports: [
    for (final (i, day) in const [0, 2, 5].indexed)
      InvitationFileReport(
        caseId: 'case-file-1-${i + 1}',
        caseNumber: 'C-2026-047$i',
        reporter: CasePerson(
          userId: 'user-reporter-$i',
          displayName: 'Reporter $i',
          isDeleted: false,
        ),
        invitationId: 'invitation-$i',
        eventTitle: 'Picnic $i',
        createdAt: fixtureNow.subtract(Duration(days: 5 - day)),
        dueAt: fixtureNow.add(Duration(days: 15 + day)),
        status: status == InvitationFileStatus.open
            ? ReportCaseStatus.received
            : ReportCaseStatus.answered,
      ),
  ],
  history: SenderHistory(
    sentTotal: 58,
    sentLast30Days: 31,
    reportedLast30Days: 3,
    cooldowns: cooldowns,
  ),
  earlierRestrictions: const [],
);
