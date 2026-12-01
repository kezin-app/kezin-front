import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

/// How a join (or a waitlist join) ended without a failure.
sealed class JoinOutcome extends Equatable {
  const JoinOutcome();

  @override
  List<Object?> get props => const [];
}

/// The server accepted it: going, a pending request or a waitlist place.
final class JoinSucceeded extends JoinOutcome {
  const JoinSucceeded(this.participation);

  final MyParticipation participation;

  @override
  List<Object?> get props => [participation];
}

/// The person backed out of the phone check or the risk acknowledgment
/// (BRQ-01 A21): nothing was sent.
final class JoinDeclined extends JoinOutcome {
  const JoinDeclined();
}

/// What a gate answer (`BeforeFirstJoinGate.ensure`) means for a join: null
/// when the person is cleared and the join goes on, [JoinDeclined] when they
/// backed out, the failure when the state could not be read.
Either<Failure, JoinOutcome>? joinGateRefusal(Either<Failure, bool> gate) =>
    gate.fold<Either<Failure, JoinOutcome>?>(
      Left.new,
      (cleared) => cleared ? null : const Right(JoinDeclined()),
    );
