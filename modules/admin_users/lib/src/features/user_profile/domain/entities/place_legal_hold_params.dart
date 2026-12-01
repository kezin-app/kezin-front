import 'package:equatable/equatable.dart';

final class PlaceLegalHoldParams extends Equatable {
  const PlaceLegalHoldParams({required this.userId, required this.reason});

  final String userId;
  final String reason;

  @override
  List<Object?> get props => [userId, reason];
}
