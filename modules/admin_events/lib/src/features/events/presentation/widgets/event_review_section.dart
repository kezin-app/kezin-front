import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The review routing of the event (BRQ-13 R3, A1): why it goes to review,
/// the always-review mark, the target and maximum deadlines and the
/// post-review flag. The deadlines are the server's; nothing is computed
/// here. A link opens the review case when the moderation module can.
class EventReviewSection extends StatelessWidget {
  const EventReviewSection({
    required this.event,
    required this.formatter,
    super.key,
  });

  final StaffEvent event;
  final EventFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final review = event.review;
    final caseId = review.reviewCaseId;
    return CaseSection(
      title: l10n.eventSectionReview,
      trailing: caseId == null
          ? null
          : DsButton(
              label: l10n.eventOpenReviewCase,
              type: DsButtonType.outlined,
              size: DsButtonSize.small,
              expand: false,
              onPressed: () => context.openAdminPath(
                AdminModerationPaths.caseOf(caseId),
              ),
            ),
      child: CaseFacts(
        facts: [
          CaseFact(
            label: l10n.eventReviewReasons,
            value: review.reasons.isEmpty
                ? l10n.eventsEmptyValue
                : review.reasons.map((item) => item.label(l10n)).join(', '),
          ),
          CaseFact(
            label: l10n.eventReviewAlways,
            value: review.alwaysReview ? l10n.eventYes : l10n.eventNo,
          ),
          CaseFact(
            label: l10n.eventReviewRequested,
            value: formatter.dateTimeOrDash(review.requestedAt),
          ),
          CaseFact(
            label: l10n.eventReviewTarget,
            value: formatter.dateTimeOrDash(review.targetDueAt),
          ),
          CaseFact(
            label: l10n.eventReviewMaximum,
            value: formatter.dateTimeOrDash(review.dueAt),
          ),
          CaseFact(
            label: l10n.eventReviewPostFlag,
            value: review.postReviewFlagged ? l10n.eventYes : l10n.eventNo,
            isAlert: review.postReviewFlagged,
          ),
          CaseFact(
            label: l10n.eventReviewRound,
            value: formatter.count(event.reviewRound),
          ),
        ],
      ),
    );
  }
}
