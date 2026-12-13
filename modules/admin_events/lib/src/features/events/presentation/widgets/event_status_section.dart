import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// Why the event is returned, hidden, removed or cancelled (BRQ-13 S1 step
/// 3, A1): the reasons as the server wrote them, the cancellation with who
/// cancelled and whether it counts in the Organizer's reputation. It shows
/// nothing for an event with none of these.
class EventStatusSection extends StatelessWidget {
  const EventStatusSection({
    required this.event,
    required this.formatter,
    this.divider = true,
    super.key,
  });

  final StaffEvent event;
  final EventFormatter formatter;

  /// The line above the section; false for the first one of the page.
  final bool divider;

  /// Whether there is anything to show.
  static bool hasContent(StaffEvent event) =>
      event.returnReason != null ||
      event.hiddenReason != null ||
      event.removedAt != null ||
      event.cancellation != null ||
      event.unpublishedByAccountStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cancellation = event.cancellation;
    final returnReason = event.returnReason;
    final hiddenReason = event.hiddenReason;
    final removedAt = event.removedAt;
    return KezinCaseSection(
      divider: divider,
      title: l10n.eventSectionStatus,
      child: KezinCaseFacts(
        facts: [
          if (returnReason != null)
            KezinCaseFact(label: l10n.eventReturnReason, value: returnReason),
          if (hiddenReason != null)
            KezinCaseFact(label: l10n.eventHiddenReason, value: hiddenReason),
          if (removedAt != null)
            KezinCaseFact(
              label: l10n.eventRemovedAt,
              value: formatter.dateTime(removedAt),
            ),
          if (event.unpublishedByAccountStatus)
            KezinCaseFact(
              label: l10n.eventUnpublishedByAccount,
              value: l10n.eventYes,
            ),
          if (cancellation != null) ...[
            KezinCaseFact(
              label: l10n.eventCancelledBy,
              value: cancellation.cancelledBy.label(l10n),
            ),
            KezinCaseFact(
              label: l10n.eventCancelledAt,
              value: formatter.dateTime(cancellation.cancelledAt),
            ),
            KezinCaseFact(
              label: l10n.eventCancelReason,
              value: l10n.cancelReasonName(cancellation.reasonCode),
            ),
            if (cancellation.reasonText case final text?)
              KezinCaseFact(label: l10n.eventCancelReasonText, value: text),
            KezinCaseFact(
              label: l10n.eventCancelCounted,
              value: cancellation.countedInReputation
                  ? l10n.eventYes
                  : l10n.eventNo,
            ),
          ],
        ],
      ),
    );
  }
}
