import 'package:equatable/equatable.dart';

/// One step of a case timeline (Received, In review, Answered ...).
class ReportCaseStep extends Equatable {
  const ReportCaseStep({required this.status, required this.at});

  /// `received`, `in_review`, `answered`, `appealed` or `closed`.
  final String status;
  final DateTime at;

  @override
  List<Object?> get props => [status, at];
}

/// The reasoned reply of a case (BRQ-11 S2 step 2, R3).
class ReportCaseReply extends Equatable {
  const ReportCaseReply({
    required this.text,
    required this.repliedAt,
    this.outcome,
    this.appealOutcome,
  });

  final String text;
  final DateTime repliedAt;

  /// `action_taken` or `no_violation_found`: all a reporter learns about
  /// another user's sanction (A8).
  final String? outcome;

  /// `upheld`, `rejected` or `resolved` for an appeal case.
  final String? appealOutcome;

  @override
  List<Object?> get props => [text, repliedAt, outcome, appealOutcome];
}

/// The user's own case, a report or an appeal (`reports_get_case`).
class ReportCase extends Equatable {
  const ReportCase({
    required this.caseId,
    required this.caseNumber,
    required this.targetTitle,
    required this.categoryLabel,
    required this.status,
    required this.createdAt,
    required this.dueAt,
    required this.timeline,
    required this.canAppeal,
    this.description,
    this.reply,
    this.appealUntil,
    this.appealOfTitle,
  });

  final String caseId;
  final String caseNumber;
  final String targetTitle;
  final String categoryLabel;
  final String? description;
  final String status;
  final DateTime createdAt;

  /// The reply deadline; it never moves (R3).
  final DateTime dueAt;
  final List<ReportCaseStep> timeline;
  final ReportCaseReply? reply;

  /// The 14-day window after the reply is open.
  final bool canAppeal;
  final DateTime? appealUntil;

  /// For an appeal case: what was appealed.
  final String? appealOfTitle;

  @override
  List<Object?> get props => [
    caseId,
    caseNumber,
    targetTitle,
    categoryLabel,
    description,
    status,
    createdAt,
    dueAt,
    timeline,
    reply,
    canAppeal,
    appealUntil,
    appealOfTitle,
  ];
}
