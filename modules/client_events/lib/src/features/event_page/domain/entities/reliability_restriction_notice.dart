import 'package:equatable/equatable.dart';

/// The viewer's own reliability restriction (Approval-only joining), private
/// to them (BRQ-02 S3, R4, R5; BRQ-05 A3, R10).
class ReliabilityRestrictionNotice extends Equatable {
  const ReliabilityRestrictionNotice({
    required this.decisionId,
    required this.reason,
    required this.appealable,
  });

  /// The decision the Appeal route files an appeal on.
  final String decisionId;

  /// The localized reason with the metric and the threshold.
  final String reason;
  final bool appealable;

  @override
  List<Object?> get props => [decisionId, reason, appealable];
}
