import 'package:client_events/src/features/event_page/domain/entities/join_outcome.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/join_event_use_case.dart';
import 'package:client_events/src/features/event_page/domain/usecases/tracked_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Joins the waitlist of a full Open event (BRQ-05 S3 step 1, R4): the same
/// gate and private gender as a join, then `participations_join_waitlist`.
/// It takes no seat and is not counted as a join.
@lazySingleton
class JoinWaitlistUseCase
    extends TrackedParticipationUseCase<JoinOutcome, JoinEventParams> {
  JoinWaitlistUseCase(this._repository);

  final ParticipationRepository _repository;

  @override
  String get operation => 'join_waitlist';

  @override
  FutureEither<JoinOutcome> execute(JoinEventParams params) async {
    final gate = await params.gate.ensure(AcknowledgmentKind.participant);
    final refusal = joinGateRefusal(gate);
    if (refusal != null) return refusal;
    final gender = params.gender;
    if (gender != null) {
      final declared = await _repository.declareGender(gender);
      final failure = declared.fold<Failure?>(
        (failure) => failure,
        (_) => null,
      );
      if (failure != null) return Left(failure);
    }
    final result = await _repository.joinWaitlist(params.eventId);
    return result.map(JoinSucceeded.new);
  }
}
