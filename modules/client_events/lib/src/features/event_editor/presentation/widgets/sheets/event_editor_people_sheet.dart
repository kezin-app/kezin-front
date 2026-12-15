import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_sheet_frame.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «Кто может присоединиться» (Figma `Editor/Sheet/People`, BRQ-04 R4,
/// R17): the capacity, the Join Policy and the event languages, prefilled
/// from the app language. A Public Event for two uses «По заявке» and says
/// why (A5); an edit cannot go below the people who joined (A9, AC6).
class EventEditorPeopleSheet extends StatefulWidget {
  const EventEditorPeopleSheet({super.key});

  @override
  State<EventEditorPeopleSheet> createState() => _EventEditorPeopleSheetState();
}

class _EventEditorPeopleSheetState extends State<EventEditorPeopleSheet> {
  @override
  void initState() {
    super.initState();
    // The stepper always shows a number: an event without a capacity takes
    // the one the sheet opens with.
    final draft = context.read<EventEditorBloc>().state.draft;
    if (draft.capacity == null) {
      _change(
        (draft) => draft.copyWith(capacity: EventDraftRules.capacityStart),
      );
    }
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
    final capacity = draft.capacity ?? EventDraftRules.capacityStart;
    final belowJoined =
        state.review.issues[EventDraftField.capacity] ==
        EventDraftIssue.capacityBelowJoined;
    final languagesError = editorIssueText(
      context,
      state,
      EventDraftField.languages,
    );
    return EventEditorSheetFrame(
      block: EventEditorBlock.people,
      title: l10n.eventEditorSectionWho,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          if (belowJoined)
            KezinBanner(
              title: l10n.eventEditCapacityTitle,
              message: l10n.eventEditCapacityMessage(
                EventDraftRules.capacityFloor(state.review.joinedCount),
              ),
              tone: KezinBannerTone.error,
            ),
          KezinNumberField(
            label: l10n.eventEditorCapacityLabel,
            value: capacity,
            min: 1,
            required: true,
            helperText: l10n.eventEditorCapacityHelper,
            errorText: editorIssueText(
              context,
              state,
              EventDraftField.capacity,
            ),
            onChanged: (value) =>
                _change((draft) => draft.copyWith(capacity: value)),
          ),
          if (draft.joinPolicyAdjusted)
            KezinBanner(
              title: l10n.eventEditorJoinAdjustedTitle,
              message: l10n.eventEditorJoinAdjusted,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing8,
            children: [
              EventEditorSheetLabel(l10n.eventEditorJoinPolicyLabel),
              KezinRadioGroup<DraftJoinPolicy>(
                groupValue: draft.joinPolicy,
                onChanged: (value) =>
                    _change((draft) => draft.copyWith(joinPolicy: value)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KezinRadio<DraftJoinPolicy>(
                      value: DraftJoinPolicy.open,
                      label: l10n.eventEditorJoinOpen,
                      description: draft.joinPolicyAdjusted
                          ? l10n.eventEditorJoinOpenUnavailable
                          : l10n.eventEditorJoinOpenDescription,
                      availability: draft.joinPolicyAdjusted
                          ? KezinFieldAvailability.disabled
                          : KezinFieldAvailability.enabled,
                    ),
                    KezinRadio<DraftJoinPolicy>(
                      value: DraftJoinPolicy.approval,
                      label: l10n.eventEditorJoinApproval,
                      description: l10n.eventEditorJoinApprovalDescription,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing8,
            children: [
              EventEditorSheetLabel(l10n.eventEditorLanguagesLabel),
              Wrap(
                spacing: KezinSpacing.spacing8,
                runSpacing: KezinSpacing.spacing8,
                children: [
                  for (final language in DraftLanguage.values)
                    KezinFilterChip(
                      label: switch (language) {
                        DraftLanguage.ru => l10n.eventEditorLanguageRu,
                        DraftLanguage.kk => l10n.eventEditorLanguageKk,
                        DraftLanguage.en => l10n.eventEditorLanguageEn,
                        DraftLanguage.other => l10n.eventEditorLanguageOther,
                      },
                      selected: draft.languages.contains(language),
                      onSelected: (selected) => _change(
                        (draft) => draft.copyWith(
                          languages: selected
                              ? {...draft.languages, language}
                              : {
                                  for (final item in draft.languages)
                                    if (item != language) item,
                                },
                        ),
                      ),
                    ),
                ],
              ),
              if (languagesError != null)
                EventEditorSheetNote(languagesError, error: true)
              else
                EventEditorSheetNote(l10n.eventEditorLanguagesHelper),
            ],
          ),
        ],
      ),
    );
  }
}
