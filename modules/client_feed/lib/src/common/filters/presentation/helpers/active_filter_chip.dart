import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';

/// One removable chip above the feed: its [label] and the filters that
/// remain when it is removed (BRQ-03 S3 step 3).
class ActiveFilterChip {
  const ActiveFilterChip({required this.label, required this.without});

  final String label;
  final FeedFilters without;
}
