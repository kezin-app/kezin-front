import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:equatable/equatable.dart';

/// What the rules say about a Draft at one instant (BRQ-04 R2–R7, R20, A3,
/// A5, A9, S5.4): the editor shows it, it holds no texts.
class EventDraftReview extends Equatable {
  const EventDraftReview({
    this.issues = const {},
    this.emptyRequired = 0,
    this.needsModeratorReview = false,
    this.startsWithinHour = false,
    this.restrictionLocked = false,
    this.joinedCount = 0,
  });

  /// One issue per invalid field; empty for a Draft that can be published.
  final Map<EventDraftField, EventDraftIssue> issues;

  /// «Осталось заполнить: N» (R20): the required values still empty.
  final int emptyRequired;

  /// A Public Event for two or a gender restriction: a moderator always
  /// looks at it before publication (S5.4, AC10).
  final bool needsModeratorReview;

  /// The start is less than an hour away: no 24 h reminder is sent (A3).
  final bool startsWithinHour;

  /// Editing an event people joined that has no restriction: one cannot be
  /// added (A9).
  final bool restrictionLocked;

  /// People who joined the event being edited; 0 for a new event.
  final int joinedCount;

  /// The issues of the fields of [block].
  Map<EventDraftField, EventDraftIssue> issuesOf(EventEditorBlock block) => {
    for (final entry in issues.entries)
      if (block.fields.contains(entry.key)) entry.key: entry.value,
  };

  /// The blocks with an issue, in page order.
  List<EventEditorBlock> get blocksWithIssues => [
    for (final block in EventEditorBlock.values)
      if (issues.keys.any(block.fields.contains)) block,
  ];

  @override
  List<Object?> get props => [
    issues,
    emptyRequired,
    needsModeratorReview,
    startsWithinHour,
    restrictionLocked,
    joinedCount,
  ];
}
