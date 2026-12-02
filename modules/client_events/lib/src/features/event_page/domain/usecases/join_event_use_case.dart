import 'dart:async';

import 'package:client_events/src/features/event_page/domain/entities/join_outcome.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:client_events/src/features/event_page/domain/usecases/tracked_participation_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

class JoinEventParams extends Equatable {
  JoinEventParams({
    required this.eventId,
    required this.gate,
    this.gender,
    this.categoryId,
    this.eventType,
    String? idempotencyKey,
  }) : idempotencyKey = idempotencyKey ?? const Uuid().v4();

  final String eventId;

  /// The checks before the first join: phone, then the risk acknowledgment
  /// (Story 104.1).
  final BeforeFirstJoinGate gate;

  /// Declared privately first when the server asked for it (Q-GENDER).
  final UserGender? gender;

  /// Anonymous analytics parameters of the event (BRQ-14 R10).
  final String? categoryId;
  final String? eventType;

  /// One per user action.
  final String idempotencyKey;

  @override
  List<Object?> get props => [
    eventId,
    gate,
    gender,
    categoryId,
    eventType,
    idempotencyKey,
  ];
}

/// Joins an event (BRQ-05 S1, S2 step 1): the gate of Story 104.1, the
/// private gender when asked for, then `participations_join_event` with one
/// `Idempotency-Key` per action. Open event: going; Approval event, or a
/// restricted viewer: a pending request. A person who backs out of the gate
/// ends with [JoinDeclined] and nothing is sent. A success is counted as the
/// anonymous `join` counter (BRQ-14 S4).
@lazySingleton
class JoinEventUseCase
    extends TrackedParticipationUseCase<JoinOutcome, JoinEventParams> {
  JoinEventUseCase(this._repository);

  final ParticipationRepository _repository;

  @override
  String get operation => 'join';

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
    final result = await _repository.join(
      params.eventId,
      idempotencyKey: params.idempotencyKey,
    );
    return result.map((participation) {
      unawaited(
        Analytics.track(
          ProductAnalyticsEvent(
            ProductAnalyticsName.join,
            categoryId: params.categoryId,
            eventType: params.eventType,
          ),
        ),
      );
      return JoinSucceeded(participation);
    });
  }
}
