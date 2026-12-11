import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_sheet_frame.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «О встрече» (Figma `Editor/Sheet/About`, BRQ-04 R3): the description
/// with its counter. The text is screened on Save and Publish (S5).
class EventEditorAboutSheet extends StatefulWidget {
  const EventEditorAboutSheet({super.key});

  @override
  State<EventEditorAboutSheet> createState() => _EventEditorAboutSheetState();
}

class _EventEditorAboutSheetState extends State<EventEditorAboutSheet> {
  late final TextEditingController _description = TextEditingController(
    text: context.read<EventEditorBloc>().state.draft.description,
  );

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    return EventEditorSheetFrame(
      block: EventEditorBlock.about,
      title: l10n.eventPageAboutTitle,
      child: KezinTextArea(
        label: l10n.eventEditorDescriptionLabel,
        controller: _description,
        autofocus: true,
        maxLength: EventDraftRules.descriptionMax,
        helperText: l10n.eventEditorErrorLength(
          EventDraftRules.descriptionMin,
          EventDraftRules.descriptionMax,
        ),
        errorText: state.contentProhibited
            ? l10n.eventEditorProhibitedDescription
            : editorIssueText(context, state, EventDraftField.description),
        onChanged: (value) {
          final bloc = context.read<EventEditorBloc>();
          bloc.add(
            EventEditorEvent.changed(
              bloc.state.draft.copyWith(description: value),
            ),
          );
        },
      ),
    );
  }
}
