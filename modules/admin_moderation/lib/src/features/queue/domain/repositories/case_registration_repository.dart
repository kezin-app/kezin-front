import 'package:admin_moderation/src/features/queue/domain/entities/case_registration.dart';
import 'package:core/core.dart';

abstract class CaseRegistrationRepository {
  /// `admin_reports_register_case`: registers a guest complaint or a staff
  /// case and answers with its number and legal deadline. Fails with a core
  /// `Failure`; the server's `details.error_code` says why
  /// (`REPORT_TARGET_NOT_FOUND`, `REPORT_CATEGORY_NOT_ALLOWED`,
  /// `REPORT_TARGET_ID_REQUIRED`).
  FutureEither<RegisteredCase> register(CaseRegistration registration);
}
