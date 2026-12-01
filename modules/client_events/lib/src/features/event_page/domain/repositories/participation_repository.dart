import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The signed-in viewer's participation in one event (`participations_*`).
abstract interface class ParticipationRepository {
  FutureEither<MyParticipation> getMine(String eventId);

  /// [idempotencyKey] is one per user action; a retry of the same action
  /// sends the same key.
  FutureEither<MyParticipation> join(
    String eventId, {
    required String idempotencyKey,
  });

  FutureEither<MyParticipation> cancelJoinRequest(String eventId);

  FutureEither<MyParticipation> joinWaitlist(String eventId);

  FutureEither<MyParticipation> leaveWaitlist(String eventId);

  FutureEither<MyParticipation> leave(String eventId);

  FutureEither<MyParticipation> confirmAttendance(String eventId);

  /// Stores the private, self-declared gender (`users_update_own_profile`).
  FutureEither<Unit> declareGender(UserGender gender);
}
