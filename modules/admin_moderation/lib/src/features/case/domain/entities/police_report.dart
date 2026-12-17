import 'package:admin_moderation/src/common/domain/entities/report_staff_ref.dart';
import 'package:equatable/equatable.dart';

/// The limits the dialog and the use case share.
abstract final class PoliceReportRules {
  static const referenceMaxLength = 200;
  static const noteMaxLength = 1000;
}

/// A police report recorded on a case (`AdminReportPoliceReport`): an
/// immutable record, with no edit or delete (BRQ-13 A9, R6).
final class PoliceReport extends Equatable {
  const PoliceReport({
    required this.id,
    required this.caseId,
    required this.reference,
    required this.reportedAt,
    required this.recordedBy,
    required this.recordedAt,
    this.note,
  });

  final String id;
  final String caseId;

  /// The number or reference the police gave.
  final String reference;

  /// When the report was made outside the app.
  final DateTime reportedAt;
  final String? note;
  final ReportStaffRef recordedBy;
  final DateTime recordedAt;

  @override
  List<Object?> get props => [
    id,
    caseId,
    reference,
    reportedAt,
    note,
    recordedBy,
    recordedAt,
  ];
}

/// A police report to record (`AdminReportPoliceReportRequest`).
final class PoliceReportRequest extends Equatable {
  const PoliceReportRequest({
    required this.caseId,
    required this.reference,
    required this.reportedAt,
    this.note,
  });

  final String caseId;
  final String reference;
  final DateTime reportedAt;
  final String? note;

  @override
  List<Object?> get props => [caseId, reference, reportedAt, note];
}
