import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What a report is about and who wrote it, as the report screens received it
/// from the path (BRQ-11 S1).
class ReportTarget extends Equatable {
  const ReportTarget({
    required this.kind,
    this.targetId,
    this.subject,
    this.authorId,
    this.authorName,
  });

  /// Builds the target from the primitives of a path. An unknown [kind]
  /// falls back to a report about the platform.
  factory ReportTarget.fromPath({
    String? kind,
    String? targetId,
    String? subject,
    String? authorId,
    String? authorName,
  }) => ReportTarget(
    kind:
        ReportTargetKind.values.asNameMap()[kind] ?? ReportTargetKind.platform,
    targetId: targetId,
    subject: subject,
    authorId: authorId,
    authorName: authorName,
  );

  final ReportTargetKind kind;
  final String? targetId;

  /// A short label of the target shown in the form.
  final String? subject;

  /// For a chat message: the author, who "Also block this user" refers to.
  final String? authorId;
  final String? authorName;

  @override
  List<Object?> get props => [kind, targetId, subject, authorId, authorName];
}
