import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:equatable/equatable.dart';

class PrivateLinkParams extends Equatable {
  const PrivateLinkParams(
    this.eventId, [
    this.limits = const PrivateLinkLimits(),
  ]);

  final String eventId;
  final PrivateLinkLimits limits;

  @override
  List<Object?> get props => [eventId, limits];
}
