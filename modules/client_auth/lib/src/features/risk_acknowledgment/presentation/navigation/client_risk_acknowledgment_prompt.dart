import 'dart:async';

import 'package:client_auth/src/features/risk_acknowledgment/domain/services/risk_acknowledgment_prompt.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/shared.dart';

/// [RiskAcknowledgmentPrompt] of the client app (Story 104.1): opens
/// [RiskAcknowledgmentRouteContract] through `routes` and completes with
/// the person's answer. Calls made while the screen is open share its
/// answer. A failing opener completes with a failure and leaves the prompt
/// usable.
class ClientRiskAcknowledgmentPrompt implements RiskAcknowledgmentPrompt {
  ClientRiskAcknowledgmentPrompt({required this._routes});

  final ClientRouteRegistry _routes;
  final Map<AcknowledgmentKind, Completer<Either<Failure, bool>>> _pending = {};

  @override
  FutureEither<bool> show(AcknowledgmentKind kind) {
    final pending = _pending[kind];
    if (pending != null) return pending.future;
    final completer = _pending[kind] = Completer<Either<Failure, bool>>();
    void complete(Either<Failure, bool> answer) {
      if (_pending[kind] == completer) _pending.remove(kind);
      if (!completer.isCompleted) completer.complete(answer);
    }

    try {
      _routes.open(
        RiskAcknowledgmentRouteContract(
          kind: kind,
          onCompleted: (accepted) => complete(Right(accepted)),
        ),
      );
    } on Object {
      // No opener, or the opener threw: the prompt stays usable.
      complete(Left(UnknownFailure(source: '$runtimeType.show')));
    }
    return completer.future;
  }
}
