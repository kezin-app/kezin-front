import 'package:admin_moderation/src/features/case/domain/entities/appeal_decision_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:core/core.dart';

abstract class AppealRepository {
  /// `admin_reports_decide_appeal`: decides the appeal and answers with the
  /// case as the server has it now (closed, with the reply and the appeal
  /// outcome). Fails with a core `Failure`; the server's
  /// `details.error_code` says why (not an appeal, pause active, case
  /// closed, template not found, case not found).
  FutureEither<CaseDetail> decideAppeal(AppealDecisionRequest request);
}
