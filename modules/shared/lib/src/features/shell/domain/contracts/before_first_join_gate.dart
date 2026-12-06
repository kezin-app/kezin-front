import 'package:core/core.dart';
import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Which acknowledgment a person gives before the first join or the first
/// publication (BRQ-01 S6, contract `UserAcknowledgmentType`).
enum AcknowledgmentKind {
  /// Before the first join: Terms and Community Rules.
  participant,

  /// Before the first publication: also the Organizer Terms.
  organizer,
}

/// The checks before a person's first join or first publication (BRQ-01 R6,
/// S6, A21, A22): the phone verification of Story 101.4, then the risk
/// acknowledgment of Story 104.1. The join flow (Epic 104) and the publish
/// flow (Epic 105) call [ensure] and continue only on `Right(true)`.
///
/// The sign-in module implements it; the client app provides it.
abstract interface class BeforeFirstJoinGate {
  /// `Right(true)` when both checks are done (at once when they already
  /// were, otherwise after the person completed the missing ones);
  /// `Right(false)` when the person backed out of one of them (the join is
  /// not completed, BRQ-01 A21); `Left` when the state could not be read.
  FutureEither<bool> ensure(AcknowledgmentKind kind);
}

/// Opens the risk acknowledgment over the current screen (BRQ-01 S6). The
/// opener reports the end to [onCompleted]: true once accepted, false when
/// the person declined or closed it.
class RiskAcknowledgmentRouteContract extends ClientRouteContract {
  const RiskAcknowledgmentRouteContract({
    required this.kind,
    required this.onCompleted,
  });

  final AcknowledgmentKind kind;
  final void Function(bool accepted) onCompleted;

  @override
  List<Object?> get props => [kind, onCompleted];
}
