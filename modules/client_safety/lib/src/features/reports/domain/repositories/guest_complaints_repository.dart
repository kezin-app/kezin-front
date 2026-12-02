import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_draft.dart';
import 'package:client_safety/src/features/reports/domain/entities/guest_complaint_receipt.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_category.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// The guest-callable report operations (`reports_list_categories` for the
/// `event` and `platform` targets, `reports_create_guest_complaint`).
abstract interface class GuestComplaintsRepository {
  FutureEither<List<ReportCategory>> categories(ReportTargetKind kind);

  FutureEither<GuestComplaintReceipt> submit(GuestComplaintDraft draft);
}
