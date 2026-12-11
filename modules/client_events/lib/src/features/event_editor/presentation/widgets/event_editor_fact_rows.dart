import 'package:client_events/src/common/event_view/presentation/widgets/event_page_fact_row.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_block_action.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The facts of the event as its page lists them, in the editor (Figma
/// `Editor/FactRow`): when, where, people, languages and the extras. A
/// filled row is the event page row with an edit icon; an empty one shows a
/// hint and «Добавить»; a row in error adds its message. The languages
/// belong to the «Кто может присоединиться» sheet.
class EventEditorFactRows extends StatelessWidget {
  const EventEditorFactRows({
    required this.onOpen,
    required this.blockKeys,
    super.key,
  });

  final ValueChanged<EventEditorBlock> onOpen;

  /// Marks the row of a block, for scrolling to its error.
  final Map<EventEditorBlock, GlobalKey> blockKeys;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    final draft = state.draft;
    final start = draft.startAt;
    final end = draft.endAt;
    final location = draft.location;
    final extras = editorExtrasText(context, draft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        EventEditorFactRow(
          key: blockKeys[EventEditorBlock.when],
          block: EventEditorBlock.when,
          icon: KezinIcons.clock,
          value: start == null || end == null
              ? null
              : editorWhenText(context, start, end),
          placeholder: l10n.eventEditorWhenPlaceholder,
          error:
              editorIssueText(context, state, EventDraftField.startAt) ??
              editorIssueText(context, state, EventDraftField.endAt),
          onOpen: onOpen,
        ),
        EventEditorFactRow(
          key: blockKeys[EventEditorBlock.where],
          block: EventEditorBlock.where,
          icon: KezinIcons.mapPin,
          value: location == null ? null : editorWhereText(location),
          placeholder: l10n.eventEditorWherePlaceholder,
          error:
              editorIssueText(context, state, EventDraftField.location) ??
              editorIssueText(context, state, EventDraftField.meetingPoint),
          onOpen: onOpen,
        ),
        EventEditorFactRow(
          key: blockKeys[EventEditorBlock.people],
          block: EventEditorBlock.people,
          icon: KezinIcons.person,
          value: draft.capacity == null
              ? null
              : editorPeopleText(context, draft),
          placeholder: l10n.eventEditorPeoplePlaceholder,
          error: editorIssueText(context, state, EventDraftField.capacity),
          onOpen: onOpen,
        ),
        EventEditorFactRow(
          block: EventEditorBlock.people,
          icon: KezinIcons.info,
          value: draft.languages.isEmpty
              ? null
              : editorLanguagesText(context, draft.languages),
          placeholder: l10n.eventEditorLanguagesLabel,
          error: editorIssueText(context, state, EventDraftField.languages),
          onOpen: onOpen,
        ),
        EventEditorFactRow(
          key: blockKeys[EventEditorBlock.extras],
          block: EventEditorBlock.extras,
          icon: KezinIcons.settings,
          value: extras,
          placeholder: l10n.eventEditorExtrasPlaceholder,
          error: [
            for (final field in EventEditorBlock.extras.fields)
              ?editorIssueText(context, state, field),
          ].firstOrNull,
          onOpen: onOpen,
        ),
      ],
    );
  }
}

/// One editable fact row: [value] when the block is filled, [placeholder]
/// otherwise, and the control that opens the sheet of [block].
class EventEditorFactRow extends StatelessWidget {
  const EventEditorFactRow({
    required this.block,
    required this.icon,
    required this.placeholder,
    required this.onOpen,
    this.value,
    this.error,
    super.key,
  });

  final EventEditorBlock block;
  final KezinIcons icon;
  final String? value;
  final String placeholder;
  final String? error;
  final ValueChanged<EventEditorBlock> onOpen;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return EventEditorBlockTap(
      onTap: () => onOpen(block),
      child: EventPageFactRow(
        icon: icon,
        text: value ?? placeholder,
        placeholder: value == null,
        error: error,
        trailing: EventEditorBlockAction(
          block: block,
          filled: value != null && error == null,
          onPressed: () => onOpen(block),
        ),
      ),
    );
  }
}
