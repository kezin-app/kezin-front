import 'dart:async';

import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_sheet_frame.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// «Название и тип» (Figma `Editor/Sheet/Header`, BRQ-04 R3, R21): the type
/// as choice chips, required and without a default, locked once the event
/// is published (§4.7); the title with its counter; the category as choice
/// chips, with «Ещё» opening the whole list.
class EventEditorHeaderSheet extends StatefulWidget {
  const EventEditorHeaderSheet({super.key});

  /// The categories shown as chips before «Ещё».
  static const int shownCategories = 5;

  @override
  State<EventEditorHeaderSheet> createState() => _EventEditorHeaderSheetState();
}

class _EventEditorHeaderSheetState extends State<EventEditorHeaderSheet> {
  late final TextEditingController _title = TextEditingController(
    text: context.read<EventEditorBloc>().state.draft.title,
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _change(EventDraft Function(EventDraft draft) update) {
    final bloc = context.read<EventEditorBloc>();
    bloc.add(EventEditorEvent.changed(update(bloc.state.draft)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    final draft = state.draft;
    final typeError = editorIssueText(
      context,
      state,
      EventDraftField.visibility,
    );
    final categoryError = editorIssueText(
      context,
      state,
      EventDraftField.category,
    );
    final selected = state.categories
        .where((item) => item.id == draft.categoryId)
        .firstOrNull;
    final shown = [
      ?selected,
      for (final category in state.categories)
        if (category.id != draft.categoryId) category,
    ].take(EventEditorHeaderSheet.shownCategories).toList();
    return EventEditorSheetFrame(
      block: EventEditorBlock.header,
      title: l10n.eventEditorSheetHeaderTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing8,
            children: [
              EventEditorSheetLabel(l10n.eventEditorTypeLabel),
              Wrap(
                spacing: KezinSpacing.spacing8,
                runSpacing: KezinSpacing.spacing8,
                children: [
                  KezinChoiceChip(
                    label: l10n.eventEditorVisibilityPublic,
                    selected: draft.visibility == DraftVisibility.public,
                    enabled: !state.isEdit,
                    onSelected: () => _change(
                      (draft) =>
                          draft.copyWith(visibility: DraftVisibility.public),
                    ),
                  ),
                  KezinChoiceChip(
                    label: l10n.eventEditorVisibilityPrivate,
                    selected: draft.visibility == DraftVisibility.private,
                    enabled: !state.isEdit,
                    onSelected: () => _change(
                      (draft) =>
                          draft.copyWith(visibility: DraftVisibility.private),
                    ),
                  ),
                ],
              ),
              if (state.isEdit)
                EventEditorSheetNote(l10n.eventEditorTypeLockedSheet)
              else if (typeError != null)
                EventEditorSheetNote(typeError, error: true),
            ],
          ),
          KezinTextField(
            label: l10n.eventEditorTitleLabel,
            controller: _title,
            required: true,
            showCounter: true,
            maxLength: EventDraftRules.titleMax,
            helperText: l10n.eventEditorErrorLength(
              EventDraftRules.titleMin,
              EventDraftRules.titleMax,
            ),
            errorText: editorIssueText(context, state, EventDraftField.title),
            textCapitalization: TextCapitalization.sentences,
            onChanged: (value) =>
                _change((draft) => draft.copyWith(title: value)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing8,
            children: [
              EventEditorSheetLabel(l10n.eventEditorCategoryLabel),
              if (state.categories.isEmpty)
                EventEditorSheetNote(
                  state.categoriesFailed
                      ? l10n.eventEditorCategoriesFailed
                      : l10n.eventEditorCategoriesEmpty,
                )
              else
                Wrap(
                  spacing: KezinSpacing.spacing8,
                  runSpacing: KezinSpacing.spacing8,
                  children: [
                    for (final category in shown)
                      KezinChoiceChip(
                        label: category.name,
                        selected: category.id == draft.categoryId,
                        onSelected: () => _change(
                          (draft) => draft.copyWith(categoryId: category.id),
                        ),
                      ),
                    if (state.categories.length > shown.length)
                      EventEditorCategoryMoreChip(
                        categories: state.categories,
                        selectedId: draft.categoryId,
                        onSelected: (id) => _change(
                          (draft) => draft.copyWith(categoryId: id),
                        ),
                      ),
                  ],
                ),
              if (categoryError != null)
                EventEditorSheetNote(categoryError, error: true),
            ],
          ),
        ],
      ),
    );
  }
}

/// «Ещё»: opens the whole list of categories above the sheet.
class EventEditorCategoryMoreChip extends StatelessWidget {
  const EventEditorCategoryMoreChip({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  final List<CatalogCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => KezinAssistChip(
    label: context.l10n.eventEditorCategoryMore,
    onPressed: () => unawaited(
      KezinMenu.show(
        context,
        title: context.l10n.eventEditorCategoriesTitle,
        selection: true,
        useRootNavigator: true,
        items: [
          for (final category in categories)
            KezinMenuItem(
              label: category.name,
              selected: category.id == selectedId,
              onSelected: () => onSelected(category.id),
            ),
        ],
      ),
    ),
  );
}
