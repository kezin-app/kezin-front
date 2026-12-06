import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What an appeal is filed against, as the appeal screen received it from the
/// path (BRQ-11 S2, S4).
class AppealTarget extends Equatable {
  const AppealTarget({
    required this.appealCaseId,
    this.subject = AppealSubject.moderationDecision,
  });

  /// Builds the target from the primitives of a path. An unknown [subject]
  /// falls back to a moderation decision.
  factory AppealTarget.fromPath({
    required String appealCaseId,
    String? subject,
  }) => AppealTarget(
    appealCaseId: appealCaseId,
    subject:
        AppealSubject.values.asNameMap()[subject] ??
        AppealSubject.moderationDecision,
  );

  /// The id of the case, moderation action or automated decision, as
  /// [subject] says.
  final String appealCaseId;
  final AppealSubject subject;

  @override
  List<Object?> get props => [appealCaseId, subject];
}
