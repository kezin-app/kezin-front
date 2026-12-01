import 'package:shared/shared.dart';

/// Shows the acknowledgment screen over the current screen and completes
/// with true once the person accepted, false when they declined or closed
/// it.
abstract interface class RiskAcknowledgmentPrompt {
  Future<bool> show(AcknowledgmentKind kind);
}
