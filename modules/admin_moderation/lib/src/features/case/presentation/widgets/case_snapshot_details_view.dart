import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_target.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_formatter.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_snapshot_lines.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// What a snapshot's payload says for one target type.
class CaseSnapshotDetailsView extends StatelessWidget {
  const CaseSnapshotDetailsView({
    required this.type,
    required this.details,
    required this.formatter,
    super.key,
  });

  final ReportTargetType type;
  final CaseSnapshotDetails details;
  final CaseFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    final facts = _facts(l10n);
    final photoType =
        type == ReportTargetType.avatar ||
        type == ReportTargetType.coverPhoto ||
        type == ReportTargetType.photo;
    if (details.isEmpty && !photoType) {
      return Text(
        l10n.caseSnapshotNoDetails,
        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        if (facts.isNotEmpty) CaseFacts(facts: facts),
        if (details.history.isNotEmpty)
          CaseSnapshotLines(
            title: l10n.caseSnapshotHistory,
            lines: [
              for (final line in details.history) _historyLine(line),
            ],
          ),
        if (details.messages.isNotEmpty)
          CaseSnapshotLines(
            title: l10n.caseSnapshotMessages,
            lines: [
              for (final message in details.messages)
                _messageLine(l10n, message),
            ],
            emphasized: [
              for (final message in details.messages) message.isReported,
            ],
          ),
      ],
    );
  }

  String _historyLine(CaseSnapshotLine line) {
    final at = line.at;
    return at == null ? line.text : '${formatter.dateTime(at)}: ${line.text}';
  }

  String _messageLine(
    AdminModerationLocalizations l10n,
    CaseSnapshotMessage message,
  ) {
    final line = l10n.caseSnapshotMessageLine(
      message.senderName ?? l10n.caseNone,
      message.text,
    );
    return message.isReported
        ? '$line (${l10n.caseSnapshotMessageReported})'
        : line;
  }

  List<CaseFact> _facts(AdminModerationLocalizations l10n) {
    final description = details.description;
    final startsAt = details.startsAt;
    final place = details.placeName;
    final about = details.about;
    final text = details.text;
    final sender = details.senderName;
    final eventTitle = details.eventTitle;
    return switch (type) {
      ReportTargetType.event => [
        if (description != null)
          CaseFact(label: l10n.caseFactDescription, value: description),
        if (startsAt != null)
          CaseFact(
            label: l10n.caseFactStartsAt,
            value: formatter.dateTime(startsAt),
          ),
        if (place != null) CaseFact(label: l10n.caseFactPlace, value: place),
      ],
      ReportTargetType.user ||
      ReportTargetType.avatar ||
      ReportTargetType.coverPhoto ||
      ReportTargetType.photo => [
        if (about != null) CaseFact(label: l10n.caseFactAbout, value: about),
      ],
      ReportTargetType.message => [
        if (text != null) CaseFact(label: l10n.caseFactMessage, value: text),
      ],
      ReportTargetType.invitation => [
        if (text != null)
          CaseFact(label: l10n.caseFactInvitationText, value: text),
        if (sender != null) CaseFact(label: l10n.caseFactSender, value: sender),
        if (eventTitle != null)
          CaseFact(label: l10n.caseFactEvent, value: eventTitle),
      ],
      ReportTargetType.platform => const [],
    };
  }
}
