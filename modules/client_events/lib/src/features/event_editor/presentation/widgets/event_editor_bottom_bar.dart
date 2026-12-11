import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The bottom of the editor: «Осталось заполнить: N» while required values
/// are empty (BRQ-04 R20) and the one action, «Опубликовать» or, on an
/// event being edited, «Сохранить». The action shows its own progress; no
/// network keeps it off (A21).
class EventEditorBottomBar extends StatelessWidget {
  const EventEditorBottomBar({
    required this.onPublish,
    required this.onSave,
    super.key,
  });

  final VoidCallback onPublish;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    final loading = state.isEdit
        ? state.saveStatus.isLoading
        : state.publishStatus.isLoading;
    final remaining = state.review.emptyRequired;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (remaining > 0)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KezinSpacing.spacing16,
              vertical: KezinSpacing.spacing8,
            ),
            child: Text(
              l10n.eventEditorRemaining(remaining),
              textAlign: TextAlign.center,
              style: context.kezinText.bodySmall?.copyWith(
                color: context.kezinColors.onSurfaceVariant,
              ),
            ),
          ),
        KezinBottomActionBar(
          primary: KezinBottomAction(
            label: state.isEdit
                ? l10n.eventEditorSave
                : l10n.eventEditorPublish,
            loading: loading,
            onPressed: loading || state.offline
                ? null
                : (state.isEdit ? onSave : onPublish),
          ),
        ),
      ],
    );
  }
}
