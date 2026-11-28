import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:core/core.dart';

abstract class CaseRepository {
  /// `admin_reports_get_case`: the case with its target snapshot, evidence,
  /// deadlines, timeline, actions and reply. Opening it is access-logged
  /// by the server (BRQ-13 R7). Fails with a core `Failure`; a `403` is
  /// `Failure.isForbidden` and a missing case a `404`.
  FutureEither<CaseDetail> getCase(String caseId);

  /// `admin_reports_list_cases` for one [query], 20 cases a page.
  FutureEither<CaseListPage> listCases({
    required CaseListQuery query,
    required int page,
  });

  /// `admin_reports_assign_case`: [assigneeStaffId] null unassigns; the
  /// server gives every open member case of a group the same assignee.
  FutureEither<CaseDetail> assignCase({
    required String caseId,
    required String? assigneeStaffId,
  });

  /// `admin_reports_triage_case`: sets the severity [severity] with an
  /// optional [note]; the server moves a received case to triaged and
  /// recomputes the target deadline (the legal deadline never changes).
  FutureEither<CaseDetail> triageCase({
    required String caseId,
    required ReportSeverity severity,
    required String? note,
  });

  /// The staff a case can be assigned to (moderator, admin, super admin).
  FutureEither<List<ReportStaffRef>> listAssignableStaff();
}
