import 'package:admin_moderation/src/features/case/domain/entities/age_check_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:core/core.dart';

abstract class AgeCheckRepository {
  /// `admin_reports_resolve_age_check`: records "Refuted" or "Confirmed
  /// minor" on a suspension with an age check; answers with the suspension
  /// as the server has it now. Fails with a core `Failure`; the server's
  /// `details.error_code` says why (decision not found, check not pending,
  /// rule required).
  FutureEither<CaseAction> resolve(AgeCheckRequest request);
}
