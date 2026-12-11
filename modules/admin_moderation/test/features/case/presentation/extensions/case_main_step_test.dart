import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_main_step.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/case_fixtures.dart';
import '../../../../helpers/event_review_fixtures.dart';

/// Only the next step of a case has a filled button.
void main() {
  test('a received report waits for its triage', () {
    expect(CaseMainStep.of(openedCase(caseDetail())), CaseMainStep.triage);
  });

  test('a triaged report with no action waits for one', () {
    expect(
      CaseMainStep.of(
        openedCase(caseDetail(status: ReportCaseStatus.triaged)),
      ),
      CaseMainStep.applyAction,
    );
  });

  test('a report with an action waits for the reply', () {
    expect(
      CaseMainStep.of(
        openedCase(
          caseDetail(
            status: ReportCaseStatus.decided,
            actions: [caseAction()],
          ),
        ),
      ),
      CaseMainStep.reply,
    );
  });

  test('an open appeal waits for its decision', () {
    expect(
      CaseMainStep.of(openedCase(appealCase())),
      CaseMainStep.decideAppeal,
    );
  });

  test('an event under review waits for the review', () {
    expect(
      CaseMainStep.of(
        openedCase(caseDetail(kind: ReportCaseKind.eventReview)),
        review: eventReview(),
      ),
      CaseMainStep.reviewEvent,
    );
  });
}
