import 'package:client_events/src/common/event_view/presentation/widgets/event_page_header.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_block_action.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The title, category and type of the event as its page shows them, in
/// the editor (Figma `Editor/Header`: Empty, Filled, Error, Locked). A tap
/// opens the «Название и тип» sheet.
class EventEditorHeaderBlock extends StatelessWidget {
  const EventEditorHeaderBlock({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    final draft = state.draft;
    final title = draft.title.trim();
    final category = state.categories
        .where((item) => item.id == draft.categoryId)
        .firstOrNull
        ?.name;
    final categoryError = state.issueOf(EventDraftField.category) != null;
    final typeError = state.issueOf(EventDraftField.visibility) != null;
    const neutral = KezinStatusTone.neutral;
    const error = KezinStatusTone.error;
    return EventEditorBlockTap(
      onTap: onOpen,
      child: EventPageHeader(
        title: title.isEmpty ? l10n.eventEditorTitlePlaceholder : title,
        titlePlaceholder: title.isEmpty,
        titleError: editorIssueText(context, state, EventDraftField.title),
        trailing: EventEditorBlockAction(
          block: EventEditorBlock.header,
          filled: title.isNotEmpty && !state.hasIssue(EventEditorBlock.header),
          onPressed: onOpen,
        ),
        labels: [
          if (categoryError)
            (label: l10n.eventEditorErrorCategory, tone: error)
          else
            (
              label: draft.categoryId == null
                  ? l10n.eventEditorCategoryMissing
                  : category ?? l10n.eventEditorCategoryLabel,
              tone: neutral,
            ),
          if (typeError)
            (label: l10n.eventEditorErrorType, tone: error)
          else
            (
              label: switch (draft.visibility) {
                DraftVisibility.public => l10n.eventEditorVisibilityPublic,
                DraftVisibility.private => l10n.eventEditorVisibilityPrivate,
                null => l10n.eventEditorTypeMissing,
              },
              tone: neutral,
            ),
        ],
        notes: [if (state.isEdit) l10n.eventEditorTypeLocked],
      ),
    );
  }
}
