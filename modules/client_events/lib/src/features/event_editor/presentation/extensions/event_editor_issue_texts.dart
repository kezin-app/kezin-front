import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:flutter/widgets.dart';

/// The texts under the invalid fields of the form (BRQ-04 A2). A field that
/// is merely empty stays quiet until the whole form is checked
/// (`showAll`); every other issue shows at once.
class EventEditorIssueTexts {
  const EventEditorIssueTexts._(this._texts);

  factory EventEditorIssueTexts.of(
    BuildContext context,
    EventDraft draft, {
    required bool showAll,
    DateTime? now,
  }) {
    final issues = EventDraftRules.validate(
      draft,
      now: now ?? DateTime.now().toUtc(),
    );
    return EventEditorIssueTexts._({
      for (final entry in issues.entries)
        if (showAll ||
            (entry.value != EventDraftIssue.required &&
                entry.value != EventDraftIssue.pointMissing))
          entry.key: _text(context, entry.key, entry.value),
    });
  }

  final Map<EventDraftField, String> _texts;

  /// The error text of [field], or null when it has none to show.
  String? operator [](EventDraftField field) => _texts[field];

  static String _text(
    BuildContext context,
    EventDraftField field,
    EventDraftIssue issue,
  ) {
    final l10n = context.l10n;
    return switch (issue) {
      EventDraftIssue.required =>
        field == EventDraftField.visibility
            ? l10n.eventEditorErrorVisibility
            : l10n.eventEditorErrorRequired,
      EventDraftIssue.tooShort || EventDraftIssue.tooLong => switch (field) {
        EventDraftField.title => l10n.eventEditorErrorLength(
          EventDraftRules.titleMin,
          EventDraftRules.titleMax,
        ),
        EventDraftField.description => l10n.eventEditorErrorLength(
          EventDraftRules.descriptionMin,
          EventDraftRules.descriptionMax,
        ),
        EventDraftField.photos => l10n.eventEditorErrorLength(
          1,
          EventDraftRules.altTextMax,
        ),
        EventDraftField.meetingPoint => l10n.eventEditorErrorLength(
          1,
          EventDraftRules.meetingNoteMax,
        ),
        _ => l10n.eventEditorErrorLength(1, EventDraftRules.equipmentMax),
      },
      EventDraftIssue.startInPast => l10n.eventEditorErrorStartInPast,
      EventDraftIssue.endNotAfterStart => l10n.eventEditorErrorEndBeforeStart,
      EventDraftIssue.capacityBelowTwo => l10n.eventEditorErrorCapacity,
      EventDraftIssue.ageBelowEighteen => l10n.eventEditorErrorAgeBelowAdult,
      EventDraftIssue.ageRangeInverted => l10n.eventEditorErrorAgeRange,
      EventDraftIssue.justificationRequired =>
        l10n.eventEditorErrorJustification,
      EventDraftIssue.restrictionEmpty => l10n.eventEditorErrorRestrictionEmpty,
      EventDraftIssue.pointMissing => l10n.eventEditorErrorPointMissing,
    };
  }
}
