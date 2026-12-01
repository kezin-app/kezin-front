import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The head of the event card: the title as the page heading and the state
/// and kind as labels (BRQ-13 S3). The refresh and back buttons are the
/// caller's.
class EventHeader extends StatelessWidget {
  const EventHeader({required this.event, required this.actions, super.key});

  final StaffEvent event;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: [
        Row(
          spacing: KezinSpacing.spacing8,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  event.title,
                  style: context.kezinText.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
        Wrap(
          spacing: KezinSpacing.spacing8,
          runSpacing: KezinSpacing.spacing8,
          children: [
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
        ),
      ],
    );
  }
}
