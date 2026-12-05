import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// New random ids (UUID v4) for `client_scan_id` and `Idempotency-Key`.
abstract interface class IdGenerator {
  Either<Failure, String> newId();
}
