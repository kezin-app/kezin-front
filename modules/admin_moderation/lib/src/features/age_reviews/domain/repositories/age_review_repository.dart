import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:core/core.dart';

abstract interface class AgeReviewRepository {
  /// `admin_users_list_age_reviews`, newest first; [status] narrows it.
  FutureEither<AgeReviewPage> list({
    required int page,
    AgeReviewStatus? status,
  });

  /// `admin_users_decide_age_review`.
  FutureEither<AgeReview> decide(AgeReviewDecisionRequest request);
}
