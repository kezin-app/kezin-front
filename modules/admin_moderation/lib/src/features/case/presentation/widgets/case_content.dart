import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/appeal_scope.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_page.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/event_review_scope.dart';
import 'package:flutter/widgets.dart';

/// An opened case on screen. A pre-publication review case (`event_review`)
/// also loads the review of its event (reasons, deadlines, state, round); an
/// appeal (`appeal`) is wrapped in an `AppealScope` for its decision, reply
/// templates and the automated decisions of the appellant; every other case
/// is the plain [CasePage] (BRQ-13 S1 step 3; BRQ-04 S4).
class CaseContent extends StatelessWidget {
  const CaseContent({
    required this.opened,
    required this.loadedAt,
    required this.refreshing,
    super.key,
  });

  final OpenedCase opened;
  final DateTime loadedAt;
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final detail = opened.detail;
    if (detail.isAppeal) {
      return AppealScope(
        userId: detail.reporter?.userId ?? detail.target.owner?.userId,
        child: CasePage(
          opened: opened,
          loadedAt: loadedAt,
          refreshing: refreshing,
        ),
      );
    }
    final eventId = detail.kind == ReportCaseKind.eventReview
        ? detail.target.id
        : null;
    if (eventId == null) {
      return CasePage(
        opened: opened,
        loadedAt: loadedAt,
        refreshing: refreshing,
      );
    }
    return EventReviewScope(
      eventId: eventId,
      builder: (context, review) => CasePage(
        opened: opened,
        loadedAt: loadedAt,
        refreshing: refreshing,
        eventReview: review,
      ),
    );
  }
}
