import 'package:equatable/equatable.dart';

final class VerifyDataRequestParams extends Equatable {
  const VerifyDataRequestParams({
    required this.userId,
    required this.requestId,
    required this.code,
  });

  final String userId;
  final String requestId;
  final String code;

  @override
  List<Object?> get props => [userId, requestId, code];
}
