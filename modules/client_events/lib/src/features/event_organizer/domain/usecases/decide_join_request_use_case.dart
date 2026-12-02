import 'package:client_events/src/features/event_organizer/domain/entities/join_request_decision.dart';
import 'package:client_events/src/features/event_organizer/domain/repositories/join_request_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class DecideJoinRequestParams extends Equatable {
  const DecideJoinRequestParams({
    required this.eventId,
    required this.participationId,
    required this.approve,
  });

  final String eventId;
  final String participationId;
  final bool approve;

  @override
  List<Object?> get props => [eventId, participationId, approve];
}

/// Approves or declines one request (BRQ-05 S2 step 2). An approval with no
/// free seat puts the person at the top of the waitlist (A5); approving a
/// reliability-restricted person is an override the server logs (R5).
@lazySingleton
class DecideJoinRequestUseCase
    extends UseCase<JoinRequestDecision, DecideJoinRequestParams> {
  DecideJoinRequestUseCase(this._repository);

  final JoinRequestRepository _repository;

  @override
  FutureEither<JoinRequestDecision> call(DecideJoinRequestParams params) =>
      params.approve
      ? _repository.approve(params.eventId, params.participationId)
      : _repository.decline(params.eventId, params.participationId);
}
