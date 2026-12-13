import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/event_review.dart';

/// The next step of an opened case. The case page has several controls at
/// once, and only the one of this step is a filled button; the others stay
/// available as outlined ones. Display only: it allows and forbids nothing.
enum CaseMainStep {
  decideAppeal,
  reviewEvent,
  triage,
  applyAction,
  reply;

  static CaseMainStep of(OpenedCase opened, {EventReview? review}) {
    final detail = opened.detail;
    if (opened.canAct && detail.canDecideAppeal) return decideAppeal;
    if (opened.canAct &&
        detail.isTriageOpen &&
        review != null &&
        review.isUnderReview) {
      return reviewEvent;
    }
    if (opened.canTriage &&
        detail.needsTriage &&
        detail.status == ReportCaseStatus.received) {
      return triage;
    }
    if (detail.canReply && detail.actions.isNotEmpty) return reply;
    return applyAction;
  }
}
