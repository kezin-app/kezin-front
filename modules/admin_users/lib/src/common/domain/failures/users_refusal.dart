import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';

/// A refusal made before any request, shaped like the server's, so one text
/// serves both (the server stays the authority).
AdminApiFailure usersRefusal(String source, int status, String code) =>
    AdminApiFailure(
      source: source,
      statusCode: status,
      errorCode: code,
      details: FailureDetails(statusCode: status),
    );
