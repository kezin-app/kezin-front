import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:equatable/equatable.dart';

/// The reasoned reply to a reporter (`AdminReportReplyRequest`).
final class ReplyRequest extends Equatable {
  const ReplyRequest({
    required this.caseId,
    required this.outcome,
    required this.templateId,
    required this.text,
    this.applyToGroup = false,
    this.isBadFaith = false,
  });

  final String caseId;
  final CaseOutcome outcome;
  final String templateId;

  /// The template text as completed by the moderator.
  final String text;

  /// Send the same reply to every open member case of the case group.
  final bool applyToGroup;

  /// An unfounded report made in bad faith (BRQ-11 R4).
  final bool isBadFaith;

  @override
  List<Object?> get props => [
    caseId,
    outcome,
    templateId,
    text,
    applyToGroup,
    isBadFaith,
  ];
}
