import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// A reply the fake server stored for a case.
class FakeReplyResult {
  const FakeReplyResult({
    required this.outcome,
    required this.isBadFaith,
    required this.text,
    required this.repliedAt,
    required this.repliedBy,
    required this.appealUntil,
  });

  final AdminReportOutcome outcome;
  final bool isBadFaith;
  final String text;
  final DateTime repliedAt;
  final AdminReportStaffRef repliedBy;
  final DateTime appealUntil;
}

/// The replies staff sent since the app started, shared by the fake queue
/// (an answered case leaves it), the fake case data source (the case shows
/// status answered, the outcome and the reply) and the fake reply data
/// source (it writes them). Keys are case ids. It stands in for the server's
/// storage until the reports backend exists.
@lazySingleton
class FakeCaseReplies {
  final Map<String, FakeReplyResult> _byCase = {};

  /// The reply of [caseId], or null if none was sent.
  FakeReplyResult? of(String caseId) => _byCase[caseId];

  void save(String caseId, FakeReplyResult result) => _byCase[caseId] = result;
}
