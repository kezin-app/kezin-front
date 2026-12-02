import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The title and the labels under it: the state ("Event ended",
/// "Event cancelled" with its reason), the category and the restriction
/// label (BRQ-04 R5; there is no "18+" badge).
class EventPageHeader extends StatelessWidget {
  const EventPageHeader({required this.event, super.key});

  final EventPageDetail event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = event.categoryName;
    final restriction = event.restrictionLabel;
    final reason = event.cancelReasonLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing12,
      children: [
        Wrap(
          spacing: KezinSpacing.spacing8,
          runSpacing: KezinSpacing.spacing8,
          children: [
            if (event.state == EventLifecycle.completed)
              KezinStatusLabel(label: l10n.eventPageEnded),
            if (event.state == EventLifecycle.underReview)
              KezinStatusLabel(label: l10n.eventPageUnderReview),
            if (event.state == EventLifecycle.hidden)
              KezinStatusLabel(label: l10n.eventPageHidden),
            if (event.state == EventLifecycle.draft)
              KezinStatusLabel(label: l10n.eventPageReturnedToDraft),
            if (event.state == EventLifecycle.cancelled)
              KezinStatusLabel(
                label: l10n.eventPageCancelled,
                tone: KezinStatusTone.error,
              ),
            if (category != null && category.isNotEmpty)
              KezinStatusLabel(label: category),
            if (restriction != null && restriction.isNotEmpty)
              KezinStatusLabel(label: restriction),
          ],
        ),
        Semantics(
          header: true,
          child: Text(
            event.title,
            style: context.kezinText.headlineSmall?.copyWith(
              color: context.kezinColors.onSurface,
            ),
          ),
        ),
        if (event.state == EventLifecycle.draft &&
            event.returnReason != null &&
            (event.returnReason ?? '').isNotEmpty)
          Text(
            l10n.eventPageReturnReason(event.returnReason ?? ''),
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
        if (event.state == EventLifecycle.cancelled &&
            reason != null &&
            reason.isNotEmpty)
          Text(
            l10n.eventPageCancelledReason(reason),
            style: context.kezinText.bodyMedium?.copyWith(
              color: context.kezinColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
