import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The head of the event card: the back action, the title as the page
/// heading with the event id, Refresh, and the state, kind and review flags
/// as labels (BRQ-13 S3).
class EventHeader extends StatelessWidget {
  const EventHeader({
    required this.event,
    required this.refreshing,
    required this.onRefresh,
    required this.onBack,
    super.key,
  });

  final StaffEvent event;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinAdminPageHeader(
      title: event.title,
      documentTitle: l10n.eventDocumentTitle(event.eventId.split('-').first),
      description: l10n.eventIdValue(event.eventId),
      onBack: onBack,
      backLabel: l10n.eventBack,
      labels: [
        KezinStatusLabel(
          label: event.state.label(l10n),
          tone: event.state.tone,
        ),
        KezinStatusLabel(label: event.kind.label(l10n)),
        if (event.review.alwaysReview)
          KezinStatusLabel(label: l10n.eventsFlagAlwaysReview),
        if (event.review.postReviewFlagged)
          KezinStatusLabel(
            label: l10n.eventsFlagPostReview,
            tone: KezinStatusTone.warning,
          ),
      ],
      actions: [
        KezinButton(
          label: l10n.eventRefresh,
          type: KezinButtonType.text,
          loading: refreshing,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}
