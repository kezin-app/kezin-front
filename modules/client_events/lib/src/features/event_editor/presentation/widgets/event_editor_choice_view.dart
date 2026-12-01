import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A Draft is kept on the device: "Continue draft" or "New event" (BRQ-04
/// S1.1, A18, AC22).
class EventEditorChoiceView extends StatelessWidget {
  const EventEditorChoiceView({
    required this.onContinue,
    required this.onNewEvent,
    super.key,
  });

  final VoidCallback onContinue;
  final VoidCallback onNewEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinAnswerPage(
      status: KezinAnswerPageStatus.empty,
      title: l10n.eventEditorChoiceTitle,
      description: l10n.eventEditorChoiceDescription,
      primaryActionLabel: l10n.eventEditorContinueDraft,
      onPrimaryAction: onContinue,
      secondaryActionLabel: l10n.eventEditorNewEvent,
      onSecondaryAction: onNewEvent,
    );
  }
}
