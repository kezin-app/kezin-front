import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The feed mode of BRQ-03 S2: on the server for a signed-in user
/// (`users_get_settings`, `users_update_settings`), on the device for a
/// guest (R7).
abstract interface class FeedModeRepository {
  /// The mode stored for the signed-in user.
  FutureEither<FeedMode> readUserMode();

  /// Stores [mode] for the signed-in user.
  FutureEither<Unit> writeUserMode(FeedMode mode);

  /// The guest's mode on the device; personalized when never set.
  FutureEither<FeedMode> readGuestMode();

  /// Keeps [mode] on the device.
  FutureEither<Unit> writeGuestMode(FeedMode mode);
}
