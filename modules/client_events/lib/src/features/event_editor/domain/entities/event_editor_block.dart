import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';

/// The blocks of the event editor, in page order; each opens its own sheet
/// (BRQ-04 S1). [fields] are the Draft fields the block shows errors for.
enum EventEditorBlock {
  header({
    EventDraftField.visibility,
    EventDraftField.title,
    EventDraftField.category,
  }),
  when({EventDraftField.startAt, EventDraftField.endAt}),
  where({EventDraftField.location, EventDraftField.meetingPoint}),
  people({EventDraftField.capacity, EventDraftField.languages}),
  extras({
    EventDraftField.restriction,
    EventDraftField.ageMin,
    EventDraftField.ageMax,
    EventDraftField.justification,
    EventDraftField.equipment,
    EventDraftField.costAmount,
    EventDraftField.costCovers,
    EventDraftField.costHowPaid,
  }),
  about({EventDraftField.description}),
  photos({EventDraftField.photos});

  const EventEditorBlock(this.fields);

  final Set<EventDraftField> fields;

  /// The block [field] belongs to.
  static EventEditorBlock of(EventDraftField field) =>
      values.firstWhere((block) => block.fields.contains(field));
}
