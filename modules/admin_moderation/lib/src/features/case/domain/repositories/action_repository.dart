import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:core/core.dart';

abstract class ActionRepository {
  /// `admin_reports_create_action`: writes one immutable action; the owner
  /// module applies its effect and the subject is told by the server
  /// (BRQ-13 S2 steps 3-4). Fails with a core `Failure`; the server's
  /// `details.error_code` says why (rule required, duration invalid, target
  /// state conflict, not revertible, already reverted, case closed).
  FutureEither<CaseAction> createAction(ActionRequest request);

  /// `admin_reports_get_action`: one action, for example the decision an
  /// appeal contests (BRQ-13 A4).
  FutureEither<CaseAction> getAction(String actionId);
}
