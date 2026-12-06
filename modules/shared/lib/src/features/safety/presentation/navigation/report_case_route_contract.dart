import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the case of the user's own report or appeal with its status, the
/// fixed deadline and the reasoned reply (BRQ-11 S2; Story 111.3). My
/// requests offers it as "Open reply"; the safety module owns the screen.
class ReportCaseRouteContract extends ClientRouteContract {
  const ReportCaseRouteContract(this.caseId);

  final String caseId;

  @override
  List<Object?> get props => [caseId];
}

/// Opens the notice of a moderation action about the user: the rule and the
/// facts relied on, never the reporter (BRQ-11 4.2, AC6; Story 111.3).
class ModerationDecisionRouteContract extends ClientRouteContract {
  const ModerationDecisionRouteContract(this.decisionId);

  final String decisionId;

  @override
  List<Object?> get props => [decisionId];
}

/// Opens the notice of an automated decision about the user: what changed,
/// the metric and the threshold, and "Appeal" (BRQ-11 S4, R7, AC8; Story
/// 111.6).
class AutomatedDecisionRouteContract extends ClientRouteContract {
  const AutomatedDecisionRouteContract(this.decisionId);

  final String decisionId;

  @override
  List<Object?> get props => [decisionId];
}
