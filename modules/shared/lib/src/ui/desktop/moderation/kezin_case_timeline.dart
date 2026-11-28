import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// One step of `KezinCaseTimeline`: a status the case entered.
@immutable
class KezinCaseTimelineEntry {
  const KezinCaseTimelineEntry({
    required this.statusLabel,
    required this.timeLabel,
    this.actorLabel,
    this.detailLabel,
    this.detailLabels = const [],
    this.trailing,
  });

  /// "Received", "Triaged"; written by the caller.
  final String statusLabel;

  /// The local date and time of the step.
  final String timeLabel;

  /// Who moved the case ("Moderator"), or null for the system.
  final String? actorLabel;

  /// A line under the step (the rule and reason of an action), or null.
  final String? detailLabel;

  /// More lines under [detailLabel]: the dates, the evidence reference and
  /// the like of an action.
  final List<String> detailLabels;

  /// A control at the end of the step (a "Restore" button). It keeps its
  /// own semantics and is not part of the entry's equality. There is no
  /// edit or delete control (R6).
  final Widget? trailing;

  @override
  bool operator ==(Object other) =>
      other is KezinCaseTimelineEntry &&
      other.statusLabel == statusLabel &&
      other.timeLabel == timeLabel &&
      other.actorLabel == actorLabel &&
      other.detailLabel == detailLabel &&
      listEquals(other.detailLabels, detailLabels);

  @override
  int get hashCode => Object.hash(
    statusLabel,
    timeLabel,
    actorLabel,
    detailLabel,
    Object.hashAll(detailLabels),
  );
}

/// `Product/Desktop/Moderation/CaseTimeline`: the steps of a case in the
/// order the server sent them (BRQ-13 S1 step 3, R6). A list of entries with
/// the status, the time and who made the step; there is no action to edit or
/// delete an entry (R6). The list is one semantics container named by
/// [label]; each entry reads "status, time, actor".
class KezinCaseTimeline extends StatelessWidget {
  const KezinCaseTimeline({
    required this.entries,
    required this.label,
    this.emptyLabel,
    super.key,
  }) : assert(label != '', 'The timeline needs its name');

  final List<KezinCaseTimelineEntry> entries;

  /// The name of the list for screen readers.
  final String label;

  /// Shown when [entries] is empty.
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    if (entries.isEmpty) {
      return Text(
        emptyLabel ?? '',
        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing8,
        children: [
          for (final entry in entries) _Entry(entry: entry),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final KezinCaseTimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final actor = entry.actorLabel;
    final detail = entry.detailLabel;
    final lines = [?detail, ...entry.detailLabels];
    final trailing = entry.trailing;
    return Semantics(
      container: true,
      explicitChildNodes: trailing != null,
      label: [entry.statusLabel, entry.timeLabel, ?actor, ...lines].join(', '),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KezinSpacing.spacing12,
        children: [
          Expanded(
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KezinSpacing.spacing12,
                children: [
                  KezinStatusLabel(label: entry.statusLabel),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: KezinSpacing.spacing2,
                      children: [
                        Text(
                          [entry.timeLabel, ?actor].join(' · '),
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        for (final line in lines)
                          Text(
                            line,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
