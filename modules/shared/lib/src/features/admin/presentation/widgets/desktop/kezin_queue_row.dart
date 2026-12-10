import 'package:flutter/foundation.dart';
import 'package:shared/src/features/admin/presentation/widgets/desktop/kezin_deadline_badge.dart';

/// One deadline of a queue row as texts (the caller writes them from the
/// server's timestamps; nothing here is computed), for `KezinDeadlineBadge`.
@immutable
class KezinQueueDeadline {
  const KezinQueueDeadline({
    required this.relativeLabel,
    required this.absoluteLabel,
    this.tone = KezinDeadlineTone.normal,
    this.markerLabel,
  });

  final String relativeLabel;
  final String absoluteLabel;
  final KezinDeadlineTone tone;
  final String? markerLabel;

  @override
  bool operator ==(Object other) =>
      other is KezinQueueDeadline &&
      other.relativeLabel == relativeLabel &&
      other.absoluteLabel == absoluteLabel &&
      other.tone == tone &&
      other.markerLabel == markerLabel;

  @override
  int get hashCode =>
      Object.hash(relativeLabel, absoluteLabel, tone, markerLabel);
}

/// One row of `KezinQueueTable` (BRQ-13 S1 step 1): the texts of a queue
/// item in the interface language. Rows are compared by identity (the table
/// keys its rows by them), so a screen builds them once per loaded page.
@immutable
class KezinQueueRow {
  const KezinQueueRow({
    required this.id,
    required this.itemKindLabel,
    required this.caseNumberLabel,
    required this.caseKindLabel,
    required this.targetTypeLabel,
    required this.title,
    required this.categoryLabel,
    required this.severityLabel,
    required this.statusLabel,
    required this.reportsCount,
    required this.assigneeLabel,
    required this.legalDeadline,
    this.targetDeadline,
    this.isOverdue = false,
    this.severitySemanticLabel,
  });

  /// Tells the row apart for the caller (the case or the case group id).
  final String id;

  /// "Case", "Case group" or "Invitation file".
  final String itemKindLabel;

  /// The case number, or the caller's dash for a group or a file.
  final String caseNumberLabel;
  final String caseKindLabel;
  final String targetTypeLabel;
  final String title;
  final String categoryLabel;
  final String severityLabel;

  /// What a screen reader says instead of [severityLabel] (`S1` is read
  /// as a level); null reads [severityLabel].
  final String? severitySemanticLabel;
  final String statusLabel;

  /// Reports behind the item: member cases of a group or file, 1 otherwise.
  final int reportsCount;
  final String assigneeLabel;

  /// The statutory deadline (`legal_due_at`).
  final KezinQueueDeadline legalDeadline;

  /// The target / triage deadline; null shows a dash.
  final KezinQueueDeadline? targetDeadline;

  /// The server's `is_overdue`: the row is marked in red.
  final bool isOverdue;
}
