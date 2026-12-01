import 'package:client_feed/src/common/filters/domain/entities/feed_filters.dart';
import 'package:core/core.dart';

/// `events_count_feed`: the live number on the filter sheet (BRQ-03 S3).
abstract interface class FeedCountRepository {
  FutureEither<int> count({required FeedQuery query, String? cityId});
}
