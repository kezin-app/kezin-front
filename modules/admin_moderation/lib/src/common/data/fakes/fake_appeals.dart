import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// An appeal decision the fake server stored for a case.
class FakeAppealResult {
  const FakeAppealResult({
    required this.outcome,
    required this.ruleCode,
    required this.reason,
    required this.text,
    required this.repliedAt,
    required this.repliedBy,
  });

  final AdminReportAppealOutcome outcome;
  final String ruleCode;
  final String reason;
  final String text;
  final DateTime repliedAt;
  final AdminReportStaffRef repliedBy;
}

/// An automated decision lifted since the app started.
class FakeLiftedDecision {
  const FakeLiftedDecision({required this.liftedAt, required this.reason});

  final DateTime liftedAt;
  final LiftReason reason;
}

/// What staff decided on appeals and lifted since the app started, shared by
/// the fake queue (a decided appeal leaves it), the fake case data source (the
/// case is closed with its reply and outcome), the fake appeal and action
/// data sources (they write) and the fake automated-decision data source (a
/// lifted decision shows lifted). Keys are case ids and automated decision
/// ids. It stands in for the server's storage until the reports backend
/// exists.
@lazySingleton
class FakeAppeals {
  final Map<String, FakeAppealResult> _byCase = {};
  final Map<String, FakeLiftedDecision> _lifted = {};

  /// The appeal decision of [caseId], or null if none was made.
  FakeAppealResult? of(String caseId) => _byCase[caseId];

  void save(String caseId, FakeAppealResult result) => _byCase[caseId] = result;

  /// The lift of [decisionId], or null while it applies.
  FakeLiftedDecision? liftOf(String decisionId) => _lifted[decisionId];

  void lift(String decisionId, FakeLiftedDecision lift) =>
      _lifted[decisionId] = lift;

  /// The id the fake server gives the [index]th (1 to 3) automated decision
  /// of [userId].
  static String automatedIdOf(String userId, int index) =>
      'fake-ad-$userId-$index';

  /// Whether [id] is an id [automatedIdOf] gives.
  static bool isKnownAutomatedId(String id) => id.startsWith('fake-ad-');
}
