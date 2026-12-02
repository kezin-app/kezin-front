import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// The snackbar text of a failed block or unblock, by `details.error_code`.
extension BlockFailureTextX on Failure {
  String blockMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (details?.errorCode) {
      // Moderators cannot be blocked (BRQ-11 S3).
      'BLOCK_TARGET_NOT_ALLOWED' => l10n.blockErrorNotAllowed,
      'CANNOT_BLOCK_SELF' => l10n.blockErrorSelf,
      'BLOCK_TARGET_NOT_FOUND' || 'BLOCK_NOT_FOUND' => l10n.blockErrorNotFound,
      _ =>
        this is NoConnectionFailure
            ? l10n.blockErrorOffline
            : l10n.blockErrorGeneric,
    };
  }

  /// A failure that never reached the server can be retried (A4).
  bool get blockRetryable =>
      this is NoConnectionFailure || this is TimeoutFailure;
}
