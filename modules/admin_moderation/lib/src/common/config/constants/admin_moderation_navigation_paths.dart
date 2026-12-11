import 'package:shared/shared.dart';

/// Pages of the moderation section that only this module opens. The pages
/// other modules open are in `AdminModerationPaths` of `shared`.
abstract final class AdminModerationNavigationPaths {
  /// The segments below the section's own, in its router.
  static const String queueSegment = '';
  static const String groupSegment = 'groups/:groupId';
  static const String fileSegment = 'files/:groupId';
  static const String ageReviewsSegment = 'age-reviews';
  static const String alertsSegment = 'alerts';
  static const String stopWordsSegment = 'stop-words';

  /// The absolute paths below `/home`.
  static const String queue = '/home/moderation';
  static const String groupPage = '/home/moderation/$groupSegment';
  static const String filePage = '/home/moderation/$fileSegment';
  static const String ageReviews = '/home/moderation/$ageReviewsSegment';
  static const String alerts = '/home/moderation/$alertsSegment';
  static const String stopWords = '/home/moderation/$stopWordsSegment';

  static String groupOf(String groupId) =>
      buildClientPath(groupPage, params: {'groupId': groupId});

  static String fileOf(String groupId) =>
      buildClientPath(filePage, params: {'groupId': groupId});
}
