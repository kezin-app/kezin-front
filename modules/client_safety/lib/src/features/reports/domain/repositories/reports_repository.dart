import 'package:client_safety/src/features/reports/domain/entities/appeal_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/automated_decision.dart';
import 'package:client_safety/src/features/reports/domain/entities/moderation_decision.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_case.dart';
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

  /// `reports_get_case`: one of the caller's own cases.
  FutureEither<ReportCase> getCase(String caseId);

  /// `reports_get_decision`: a moderation action about the caller.
  FutureEither<ModerationDecision> getDecision(String decisionId);

  /// `reports_get_automated_decision`: an automated measure about the caller.
  FutureEither<AutomatedDecision> getAutomatedDecision(String decisionId);

  /// `reports_create_appeal`: a linked appeal case with its own deadline.
  FutureEither<ReportReceipt> createAppeal(
    AppealDraft draft,
    List<String> evidenceMediaIds,
  );
}
