import 'package:equatable/equatable.dart';

/// A moderation action about the user (`reports_get_decision`): the rule and
/// the facts relied on, never the reporter (BRQ-11 4.2, AC6).
class ModerationDecision extends Equatable {
  const ModerationDecision({
    required this.decisionId,
    required this.title,
    required this.ruleTitle,
    required this.ruleCode,
    required this.facts,
    required this.decidedAt,
    required this.canAppeal,
    this.endsAt,
    this.appealUntil,
  });

  final String decisionId;
  final String title;
  final String ruleTitle;
  final String ruleCode;
  final String facts;
  final DateTime decidedAt;
  final DateTime? endsAt;
  final bool canAppeal;
  final DateTime? appealUntil;

  @override
  List<Object?> get props => [
    decisionId,
    title,
    ruleTitle,
    ruleCode,
    facts,
    decidedAt,
    endsAt,
    canAppeal,
    appealUntil,
  ];
}
