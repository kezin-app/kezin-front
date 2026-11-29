import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:core/core.dart';

abstract class PoliceReportRepository {
  /// `admin_reports_record_police_report`: records that the case was
  /// reported to the police; the record is immutable. Fails with a core
  /// `Failure`; the server's `details.error_code` says why
  /// (`REPORT_CASE_NOT_FOUND`).
  FutureEither<PoliceReport> record(PoliceReportRequest request);
}
