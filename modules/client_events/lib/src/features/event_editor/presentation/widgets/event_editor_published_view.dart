import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// What a publication ended with (BRQ-04 S1.5, S4): «Встреча опубликована»
/// for an event that is live, «Отправлена на проверку» for a Public Event
/// that waits for the moderator (AC9). The first action opens the event
/// page; the second shares a Private Event or goes back.
class EventEditorPublishedView extends StatelessWidget {
  const EventEditorPublishedView({
    required this.published,
    required this.visibility,
    required this.onOpenEvent,
    required this.onShare,
    required this.onHome,
    super.key,
  });

  final PublishResult published;
  final DraftVisibility? visibility;
  final VoidCallback onOpenEvent;
  final VoidCallback onShare;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (published.underReview) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.success,
        illustration: StatusIllustration.success,
        title: l10n.eventEditorUnderReviewTitle,
        description: l10n.eventEditorUnderReviewMessage,
        primaryActionLabel: l10n.eventEditorToEvent,
        onPrimaryAction: onOpenEvent,
        secondaryActionLabel: l10n.eventEditorToHome,
        onSecondaryAction: onHome,
      );
    }
    final private = visibility == DraftVisibility.private;
    return KezinAnswerPage(
      status: KezinAnswerPageStatus.success,
      illustration: StatusIllustration.success,
      title: l10n.eventEditorPublishedTitle,
      description: private
          ? l10n.eventEditorPublishedPrivate
          : l10n.eventEditorPublishedPublic,
      primaryActionLabel: l10n.eventEditorOpenEvent,
      onPrimaryAction: onOpenEvent,
      secondaryActionLabel: private
          ? l10n.eventEditorShare
          : l10n.eventEditorToHome,
      onSecondaryAction: private ? onShare : onHome,
    );
  }
}
