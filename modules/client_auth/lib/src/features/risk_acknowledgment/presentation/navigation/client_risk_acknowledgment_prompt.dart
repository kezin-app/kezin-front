import 'dart:async';

import 'package:client_auth/src/features/risk_acknowledgment/domain/services/risk_acknowledgment_prompt.dart';
import 'package:shared/shared.dart';

/// [RiskAcknowledgmentPrompt] of the client app (Story 104.1): opens
/// [RiskAcknowledgmentRouteContract] through `routes` and completes with
/// the person's answer. Calls made while the screen is open share its
/// answer. A failing opener completes with false and leaves the prompt
/// usable.
class ClientRiskAcknowledgmentPrompt implements RiskAcknowledgmentPrompt {
  ClientRiskAcknowledgmentPrompt({required this._routes});

  final ClientRouteRegistry _routes;
  final Map<AcknowledgmentKind, Completer<bool>> _pending = {};

  @override
  Future<bool> show(AcknowledgmentKind kind) {
    final pending = _pending[kind];
    if (pending != null) return pending.future;
    final completer = _pending[kind] = Completer<bool>();
    void complete({required bool accepted}) {
      if (_pending[kind] == completer) _pending.remove(kind);
      if (!completer.isCompleted) completer.complete(accepted);
    }

    try {
      _routes.open(
        RiskAcknowledgmentRouteContract(
          kind: kind,
          onCompleted: (accepted) => complete(accepted: accepted),
        ),
      );
    } on Object {
      // No opener, or the opener threw: not accepted, the prompt stays usable.
      complete(accepted: false);
    }
    return completer.future;
  }
}
