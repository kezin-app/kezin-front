import 'package:core/core.dart';

abstract interface class StaffPushTokenRepository {
  /// `admin_notifications_register_staff_push_token`.
  FutureEither<void> register(String token);

  /// `admin_notifications_delete_staff_push_token` (idempotent).
  FutureEither<void> unregister();
}
