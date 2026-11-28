import 'package:shared/src/navigation/pending_intent.dart';

/// Keeps the one [PendingIntent] of the device (BRQ-01 R4, A5): saving
/// replaces the old one, and an intent older than 24 hours is gone.
abstract interface class PendingIntentStore {
  /// Stores [intent] in place of any earlier one.
  Future<void> save(PendingIntent intent);

  /// Returns the stored intent and removes it; null when none, expired or
  /// unreadable.
  Future<PendingIntent?> take();

  /// Returns the stored intent without removing it; null when none,
  /// expired or unreadable.
  Future<PendingIntent?> peek();

  /// Removes the stored intent.
  Future<void> clear();
}
