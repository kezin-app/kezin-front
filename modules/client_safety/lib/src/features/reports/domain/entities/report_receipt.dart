import 'package:equatable/equatable.dart';

/// The acknowledgment of a report (BRQ-11 S1 step 3, R2, AC1): the case
/// number and the reply deadline, 20 calendar days after submission.
class ReportReceipt extends Equatable {
  const ReportReceipt({
    required this.caseId,
    required this.caseNumber,
    required this.dueAt,
    required this.isExisting,
  });

  final String caseId;
  final String caseNumber;
  final DateTime dueAt;

  /// The same target and category was reported before: the existing case
  /// comes back and no new one is created (A3, AC4).
  final bool isExisting;

  @override
  List<Object?> get props => [caseId, caseNumber, dueAt, isExisting];
}
