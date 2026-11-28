import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:equatable/equatable.dart';

/// A reply template for reporters (`AdminReportReplyTemplate`, purpose
/// `reporter_reply`): the server's localized title and body. The body may
/// hold the placeholder `{case_number}`; the moderator completes the rest.
final class ReplyTemplate extends Equatable {
  const ReplyTemplate({
    required this.id,
    required this.title,
    required this.body,
    this.outcome,
  });

  /// The placeholder the client fills in.
  static const caseNumberPlaceholder = '{case_number}';

  final String id;
  final String title;
  final String body;

  /// The outcome the template is written for; null fits either.
  final CaseOutcome? outcome;

  /// Whether the template can be used for [chosen]: it has no outcome of its
  /// own, nothing is chosen yet, or the two are the same.
  bool fits(CaseOutcome? chosen) =>
      chosen == null || outcome == null || outcome == chosen;

  /// The body with the case number filled in.
  String textFor(String caseNumber) =>
      body.replaceAll(caseNumberPlaceholder, caseNumber);

  @override
  List<Object?> get props => [id, title, body, outcome];
}
