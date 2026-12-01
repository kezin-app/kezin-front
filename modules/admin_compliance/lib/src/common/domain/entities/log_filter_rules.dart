import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';

/// Checks of the filters both logs share, run before any request so the
/// server's `VALIDATION_ERROR` is never needed for a shape the client can
/// see (BRQ-13 4.7).
abstract final class LogFilterRules {
  static final _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$',
  );

  /// Whether [value] is empty (no filter) or an identifier.
  static bool isUuidOrEmpty(String? value) =>
      value == null || value.trim().isEmpty || _uuid.hasMatch(value.trim());

  /// A `422 VALIDATION_ERROR` failure of [source].
  static Failure invalid(String source) => AdminApiFailure(
    source: source,
    statusCode: 422,
    errorCode: 'VALIDATION_ERROR',
    details: const FailureDetails(statusCode: 422),
  );

  /// A `422` failure of [source] with the server's [errorCode].
  static Failure unprocessable(String source, String errorCode) =>
      AdminApiFailure(
        source: source,
        statusCode: 422,
        errorCode: errorCode,
        details: const FailureDetails(statusCode: 422),
      );

  /// A `403 FORBIDDEN` failure of [source]: the role may not use the
  /// operation, so no request is made.
  static Failure forbidden(String source) => AdminApiFailure(
    source: source,
    statusCode: 403,
    errorCode: 'FORBIDDEN',
    details: const FailureDetails(statusCode: 403),
  );

  /// The text to send for a text filter: trimmed, or null when empty.
  static String? text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
