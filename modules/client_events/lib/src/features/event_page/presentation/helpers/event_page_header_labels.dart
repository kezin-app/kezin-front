import 'package:client_events/src/common/event_view/presentation/widgets/event_page_header.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The labels under the title of the event page: the state ("Event ended",
/// "Event cancelled"), the category and the restriction label (BRQ-04 R5;
/// there is no "18+" badge).
List<EventPageHeaderLabel> eventHeaderLabels(
  BuildContext context,
  EventPageDetail event,
) {
  final l10n = context.l10n;
  final category = event.categoryName;
  final restriction = event.restrictionLabel;
  const neutral = KezinStatusTone.neutral;
  return [
    if (event.state == EventLifecycle.completed)
      (label: l10n.eventPageEnded, tone: neutral),
    if (event.state == EventLifecycle.underReview)
      (label: l10n.eventPageUnderReview, tone: neutral),
    if (event.state == EventLifecycle.hidden)
      (label: l10n.eventPageHidden, tone: neutral),
    if (event.state == EventLifecycle.draft)
      (label: l10n.eventPageReturnedToDraft, tone: neutral),
    if (event.state == EventLifecycle.cancelled)
      (label: l10n.eventPageCancelled, tone: KezinStatusTone.error),
    if (category != null && category.isNotEmpty)
      (label: category, tone: neutral),
    if (restriction != null && restriction.isNotEmpty)
      (label: restriction, tone: neutral),
  ];
}

/// The notes under the labels: why a moderator returned the event to Draft
/// and why it was cancelled.
List<String> eventHeaderNotes(BuildContext context, EventPageDetail event) {
  final l10n = context.l10n;
  final returnReason = event.returnReason;
  // What the Organizer typed for "Other" says more than the category; the
  // server sends it to the author and to going participants only (BRQ-04 S3).
  final cancelText = event.cancelReasonText?.trim() ?? '';
  final cancelReason = cancelText.isEmpty
      ? event.cancelReasonLabel
      : cancelText;
  return [
    if (event.state == EventLifecycle.draft &&
        returnReason != null &&
        returnReason.isNotEmpty)
      l10n.eventPageReturnReason(returnReason),
    if (event.state == EventLifecycle.cancelled &&
        cancelReason != null &&
        cancelReason.isNotEmpty)
      l10n.eventPageCancelledReason(cancelReason),
  ];
}
