import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:equatable/equatable.dart';

final class CreateDataRequestParams extends Equatable {
  const CreateDataRequestParams({
    required this.userId,
    required this.kind,
    required this.channel,
    this.receivedAt,
    this.note,
  });

  final String userId;
  final DataRequestKind kind;
  final DataRequestChannel channel;

  /// When the request reached the company; now when null.
  final DateTime? receivedAt;
  final String? note;

  @override
  List<Object?> get props => [userId, kind, channel, receivedAt, note];
}
