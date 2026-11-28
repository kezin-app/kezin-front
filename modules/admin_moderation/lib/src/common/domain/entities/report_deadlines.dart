import 'package:equatable/equatable.dart';

/// The deadlines of a queue item exactly as the server sent them
/// (`AdminReportDeadlines`). The client computes none: the legal deadline
/// is `due_at` (20 calendar days) or, for an objection, `review_due_at`
/// (3 working days), and [isOverdue] and [deadlineAlertedAt] (the 80 %
/// marker) are the server's (BRQ-13 R1, A2; NFR-11).
final class ReportDeadlines extends Equatable {
  const ReportDeadlines({
    required this.createdAt,
    required this.legalDueAt,
    required this.isOverdue,
    this.targetDueAt,
    this.triageDueAt,
    this.deadlineAlertedAt,
    this.overdueAt,
  });

  final DateTime createdAt;
  final DateTime legalDueAt;
  final DateTime? targetDueAt;
  final DateTime? triageDueAt;

  /// Set at 80 % of the legal deadline.
  final DateTime? deadlineAlertedAt;
  final DateTime? overdueAt;
  final bool isOverdue;

  /// The target / triage deadline shown beside the legal one: the target
  /// deadline, else the triage deadline.
  DateTime? get nearTermDueAt => targetDueAt ?? triageDueAt;

  @override
  List<Object?> get props => [
    createdAt,
    legalDueAt,
    targetDueAt,
    triageDueAt,
    deadlineAlertedAt,
    overdueAt,
    isOverdue,
  ];
}
