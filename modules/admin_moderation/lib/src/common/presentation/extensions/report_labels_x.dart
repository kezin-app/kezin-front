import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';

extension ReportCaseKindLabelX on ReportCaseKind {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    ReportCaseKind.report => l10n.queueKindReport,
    ReportCaseKind.appeal => l10n.queueKindAppeal,
    ReportCaseKind.guestComplaint => l10n.queueKindGuestComplaint,
    ReportCaseKind.eventReview => l10n.queueKindEventReview,
    ReportCaseKind.staffReport => l10n.queueKindStaffReport,
  };
}

extension ReportTargetTypeLabelX on ReportTargetType {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    ReportTargetType.event => l10n.queueTargetEvent,
    ReportTargetType.user => l10n.queueTargetUser,
    ReportTargetType.avatar => l10n.queueTargetAvatar,
    ReportTargetType.coverPhoto => l10n.queueTargetCoverPhoto,
    ReportTargetType.message => l10n.queueTargetMessage,
    ReportTargetType.invitation => l10n.queueTargetInvitation,
    ReportTargetType.platform => l10n.queueTargetPlatform,
    ReportTargetType.photo => l10n.queueTargetPhoto,
  };
}

extension ReportCaseStatusLabelX on ReportCaseStatus {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    ReportCaseStatus.received => l10n.queueStatusReceived,
    ReportCaseStatus.triaged => l10n.queueStatusTriaged,
    ReportCaseStatus.decided => l10n.queueStatusDecided,
    ReportCaseStatus.answered => l10n.queueStatusAnswered,
    ReportCaseStatus.appealed => l10n.queueStatusAppealed,
    ReportCaseStatus.closed => l10n.queueStatusClosed,
  };
}

/// The label of a report category code (`r1` to `r17`); an unknown code
/// shows as the code in capitals.
String reportCategoryLabel(AdminModerationLocalizations l10n, String code) =>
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

extension ReportSeveritySpokenX on ReportSeverity {
  /// What a screen reader says for the `S1`–`S4` code: "Severity level 1".
  String spoken(AdminModerationLocalizations l10n) =>
      l10n.severitySpoken(index + 1);
}
