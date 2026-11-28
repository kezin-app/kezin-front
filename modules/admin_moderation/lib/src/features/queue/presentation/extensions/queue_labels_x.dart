import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_case_status.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_target_type.dart';

extension QueueItemKindLabelX on QueueItemKind {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    QueueItemKind.singleCase => l10n.queueItemCase,
    QueueItemKind.caseGroup => l10n.queueItemCaseGroup,
    QueueItemKind.invitationFile => l10n.queueItemInvitationFile,
  };
}

extension QueueCaseKindLabelX on QueueCaseKind {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    QueueCaseKind.report => l10n.queueKindReport,
    QueueCaseKind.appeal => l10n.queueKindAppeal,
    QueueCaseKind.guestComplaint => l10n.queueKindGuestComplaint,
    QueueCaseKind.eventReview => l10n.queueKindEventReview,
    QueueCaseKind.staffReport => l10n.queueKindStaffReport,
  };
}

extension QueueTargetTypeLabelX on QueueTargetType {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    QueueTargetType.event => l10n.queueTargetEvent,
    QueueTargetType.user => l10n.queueTargetUser,
    QueueTargetType.avatar => l10n.queueTargetAvatar,
    QueueTargetType.coverPhoto => l10n.queueTargetCoverPhoto,
    QueueTargetType.message => l10n.queueTargetMessage,
    QueueTargetType.invitation => l10n.queueTargetInvitation,
    QueueTargetType.platform => l10n.queueTargetPlatform,
    QueueTargetType.photo => l10n.queueTargetPhoto,
  };
}

extension QueueCaseStatusLabelX on QueueCaseStatus {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    QueueCaseStatus.received => l10n.queueStatusReceived,
    QueueCaseStatus.triaged => l10n.queueStatusTriaged,
    QueueCaseStatus.decided => l10n.queueStatusDecided,
    QueueCaseStatus.answered => l10n.queueStatusAnswered,
    QueueCaseStatus.appealed => l10n.queueStatusAppealed,
    QueueCaseStatus.closed => l10n.queueStatusClosed,
  };
}

/// The label of a report category code (`r1` to `r17`); an unknown code
/// shows as the code in capitals.
String queueCategoryLabel(AdminModerationLocalizations l10n, String code) =>
    switch (code.toLowerCase()) {
      'r1' => l10n.queueCategoryR1,
      'r2' => l10n.queueCategoryR2,
      'r3' => l10n.queueCategoryR3,
      'r4' => l10n.queueCategoryR4,
      'r5' => l10n.queueCategoryR5,
      'r6' => l10n.queueCategoryR6,
      'r7' => l10n.queueCategoryR7,
      'r8' => l10n.queueCategoryR8,
      'r9' => l10n.queueCategoryR9,
      'r10' => l10n.queueCategoryR10,
      'r11' => l10n.queueCategoryR11,
      'r12' => l10n.queueCategoryR12,
      'r13' => l10n.queueCategoryR13,
      'r14' => l10n.queueCategoryR14,
      'r15' => l10n.queueCategoryR15,
      'r16' => l10n.queueCategoryR16,
      'r17' => l10n.queueCategoryR17,
      _ => code.toUpperCase(),
    };
