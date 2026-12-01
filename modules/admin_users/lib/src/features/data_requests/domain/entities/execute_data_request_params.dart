import 'package:equatable/equatable.dart';

final class ExecuteDataRequestParams extends Equatable {
  const ExecuteDataRequestParams({
    required this.userId,
    required this.requestId,
  });

  final String userId;
  final String requestId;

  @override
  List<Object?> get props => [userId, requestId];
}
