import 'package:equatable/equatable.dart';

/// An automated measure about the user (`reports_get_automated_decision`,
/// BRQ-11 S4 step 1, R7, AC8): what changed, the metric against its
/// threshold, the duration or how to lift it, and the appeal when one was
/// filed. Protected attributes are never part of it (R7).
class AutomatedDecision extends Equatable {
  const AutomatedDecision({
    required this.decisionId,
    required this.title,
    required this.explanation,
    required this.howToLift,
    required this.appliedAt,
    required this.isLifted,
    required this.canAppeal,
    this.metricLabel,
    this.comparisonText,
    this.endsAt,
    this.liftedAt,
    this.appealCaseId,
    this.appealStatus,
    this.appealOutcome,
  });

  final String decisionId;

  /// Localized, for example "Approval-only joining".
  final String title;

  /// Localized "what changed".
  final String explanation;

  /// Localized metric name; null when the measure has no metric.
  final String? metricLabel;

  /// Localized comparison, for example "40 % < 50 %" (AC8).
  final String? comparisonText;

  /// Localized condition or end that lifts the measure.
  final String howToLift;

  final DateTime appliedAt;

  /// A fixed end; null while it lasts until the metric recovers.
  final DateTime? endsAt;

  /// Applied → Lifted (BRQ-11 4.6).
  final bool isLifted;
  final DateTime? liftedAt;

  /// True while the measure applies and no appeal was filed.
  final bool canAppeal;

  /// The appeal case once filed, with its status and outcome keys.
  final String? appealCaseId;
  final String? appealStatus;
  final String? appealOutcome;

  @override
  List<Object?> get props => [
    decisionId,
    title,
    explanation,
    metricLabel,
    comparisonText,
    howToLift,
    appliedAt,
    endsAt,
    isLifted,
    liftedAt,
    canAppeal,
    appealCaseId,
    appealStatus,
    appealOutcome,
  ];
}
