import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';

/// The filters on the device (BRQ-03 R7): they stay after a restart and
/// never leave the device except as request values.
abstract interface class FeedFiltersRepository {
  /// The stored filters; empty when none or unreadable.
  Future<FeedFilters> read();

  /// Stores [filters]; empty filters delete the value.
  Future<void> write(FeedFilters filters);
}
