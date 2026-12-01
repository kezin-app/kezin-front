import 'package:equatable/equatable.dart';

/// Set ([isCommercial] true) or clear the Commercial badge of [userId] with
/// a [reason] (BRQ-02 S7, A11; BRQ-13 R6).
final class CommercialBadgeParams extends Equatable {
  const CommercialBadgeParams({
    required this.userId,
    required this.isCommercial,
    required this.reason,
  });

  final String userId;
  final bool isCommercial;
  final String reason;

  @override
  List<Object?> get props => [userId, isCommercial, reason];
}
