import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_block_action.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «О встрече» as the event page shows it, in the editor (Figma
/// `Editor/About`: Empty, Filled, Error). A tap opens the description
/// sheet.
class EventEditorAboutBlock extends StatelessWidget {
  const EventEditorAboutBlock({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final state = context.watch<EventEditorBloc>().state;
    final description = state.draft.description.trim();
    final error = editorIssueText(context, state, EventDraftField.description);
    final filled = description.isNotEmpty && error == null;
    return EventEditorBlockTap(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing24,
        children: [
          KezinSectionHeader(
            title: l10n.eventPageAboutTitle,
            actionLabel: filled ? l10n.eventEditorChange : l10n.eventEditorAdd,
            onAction: onOpen,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing4,
            children: [
              Text(
                description.isEmpty
                    ? l10n.eventEditorAboutPlaceholder
                    : description,
                style: text.bodyMedium?.copyWith(
                  color: description.isEmpty
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
              if (error != null)
                Text(
                  error,
                  style: text.bodySmall?.copyWith(color: scheme.error),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
