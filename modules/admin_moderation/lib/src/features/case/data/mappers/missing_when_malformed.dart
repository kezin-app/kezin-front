import 'package:admin_api/admin_api.dart';
import 'package:core/core.dart';

/// Reading one record takes nothing but its id, so a `422` means the id in
/// the address is malformed: no such record exists, and it reads as the
/// not-found [errorCode] does.
Failure missingWhenMalformed(Failure failure, {required String errorCode}) {
  if (failure is! AdminApiFailure || failure.statusCode != 422) return failure;
  return AdminApiFailure(
    source: failure.source,
    statusCode: 404,
    errorCode: errorCode,
    details: const FailureDetails(statusCode: 404),
  );
}
