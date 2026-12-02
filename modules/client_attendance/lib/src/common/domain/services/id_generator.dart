/// New random ids (UUID v4) for `client_scan_id` and `Idempotency-Key`.
abstract interface class IdGenerator {
  String newId();
}
