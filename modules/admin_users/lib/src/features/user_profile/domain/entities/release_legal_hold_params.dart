import 'package:equatable/equatable.dart';

final class ReleaseLegalHoldParams extends Equatable {
  const ReleaseLegalHoldParams({
    required this.userId,
    required this.holdId,
    required this.reason,
  });

  final String userId;
  final String holdId;
  final String reason;

  @override
  List<Object?> get props => [userId, holdId, reason];
}
