import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// `reports_list_categories` and `reports_create_report`.
abstract interface class ReportsRepository {
  FutureEither<List<ReportCategory>> categories(ReportTargetKind kind);

  /// Sends [draft] with its `Idempotency-Key`; [evidenceMediaIds] are the
  /// uploaded screenshots.
  FutureEither<ReportReceipt> create(
    ReportDraft draft,
    List<String> evidenceMediaIds,
  );
}
