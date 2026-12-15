import 'package:admin_api/admin_api.dart';

/// What triage changed on a seeded case: the severity staff chose, the
/// status it moved to and the target deadline the server recomputed.
class FakeTriageResult {
  const FakeTriageResult({
    required this.severity,
    required this.status,
    required this.targetDueAt,
    required this.triagedAt,
  });

  final AdminReportSeverity severity;
  final AdminReportCaseStatus status;
  final DateTime targetDueAt;

  /// Null for a seeded severity nobody set at triage.
  final DateTime? triagedAt;
}

/// The triage staff did since the app started, shared by the fake queue and
/// the fake case data source so that a severity set in a case shows in the
/// queue (BRQ-13 S1 step 4). Keys are case ids. It stands in for the
/// server's storage until the reports backend exists.
class FakeCaseTriage {
  final Map<String, FakeTriageResult> _results = {};

  /// The triage of [caseId], or null if staff did none.
  FakeTriageResult? of(String caseId) => _results[caseId];

  void save(String caseId, FakeTriageResult result) =>
      _results[caseId] = result;
}
