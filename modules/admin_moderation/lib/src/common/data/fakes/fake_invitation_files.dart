import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// A decision the fake server stored for an invitation file.
class FakeFileResolution {
  const FakeFileResolution({
    required this.decision,
    required this.decidedAt,
    required this.decidedBy,
    this.ruleCode,
    this.reason,
    this.cooldownUntil,
    this.confirmedAutomated = false,
  });

  final AdminReportInvitationFileResolveRequestDecision decision;
  final DateTime decidedAt;
  final AdminReportStaffRef decidedBy;
  final String? ruleCode;
  final String? reason;

  /// When the cooldown the moderator started ends; null for none.
  final DateTime? cooldownUntil;

  /// "Invitation cooldown" confirmed the automatic one, so no second action
  /// was written (BRQ-13 A25).
  final bool confirmedAutomated;
}

/// What staff decided on invitation files since the app started, shared by
/// the fake invitation-file data source (it writes and reads) so a decided
/// file shows its decision. The member cases get their replies in
/// `FakeCaseReplies`, so the fake queue and case sources already agree. Keys
/// are group ids. It stands in for the server's storage until the reports
/// backend exists.
@lazySingleton
class FakeInvitationFiles {
  final Map<String, FakeFileResolution> _byGroup = {};

  /// The decision of [groupId], or null while it is open.
  FakeFileResolution? of(String groupId) => _byGroup[groupId];

  void save(String groupId, FakeFileResolution resolution) =>
      _byGroup[groupId] = resolution;
}
