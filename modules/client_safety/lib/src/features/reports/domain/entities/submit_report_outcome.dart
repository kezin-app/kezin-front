import 'package:client_safety/src/features/reports/domain/entities/report_receipt.dart';

/// How a report left the device.
sealed class SubmitReportOutcome {
  const SubmitReportOutcome();
}

/// The server received it; the acknowledgment shows the case number.
final class ReportDelivered extends SubmitReportOutcome {
  const ReportDelivered(this.receipt, {this.blocked = false});

  final ReportReceipt receipt;

  /// The author was blocked as well ("Also block this user").
  final bool blocked;
}

/// There was no network: the report waits on the device and is sent on
/// reconnect; no acknowledgment is shown until the server's receipt (A4).
final class ReportQueued extends SubmitReportOutcome {
  const ReportQueued();
}
