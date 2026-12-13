import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:equatable/equatable.dart';

/// What a reply template is written for (`AdminReportTemplatePurpose`).
enum ReplyTemplatePurpose { reporterReply, appealReply, invitationFileReply }

/// A reply template for reporters (`AdminReportReplyTemplate`, purpose
/// `reporter_reply`): the server's localized title and body. The body may
/// hold the placeholder `{case_number}`; the moderator completes the rest.
final class ReplyTemplate extends Equatable {
  const ReplyTemplate({
    required this.id,
    required this.title,
    required this.body,
    this.outcome,
    this.appealOutcome,
  });

  /// The placeholder for the case number. The server replaces it in a sent
  /// reply with the number of the case each reply goes to.
  static const caseNumberPlaceholder = '{case_number}';

  final String id;
  final String title;
  final String body;

  /// The outcome the template is written for; null fits either.
  final CaseOutcome? outcome;

  /// The appeal outcome an `appeal_reply` template is written for (upheld or
  /// rejected); null fits either.
  final AppealOutcome? appealOutcome;

  /// Whether the template can be used for [chosen]: it has no outcome of its
  /// own, nothing is chosen yet, or the two are the same.
  bool fits(CaseOutcome? chosen) =>
      chosen == null || outcome == null || outcome == chosen;

  /// Whether an appeal reply template can be used for [chosen]: it has no
  /// outcome of its own, nothing is chosen yet, or the two are the same.
  bool fitsAppeal(AppealOutcome? chosen) =>
      chosen == null || appealOutcome == null || appealOutcome == chosen;

  /// The body with the case number filled in.
  String textFor(String caseNumber) =>
      body.replaceAll(caseNumberPlaceholder, caseNumber);

  @override
  List<Object?> get props => [id, title, body, outcome, appealOutcome];
}
