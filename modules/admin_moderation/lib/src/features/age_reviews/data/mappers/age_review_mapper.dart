import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';

extension AgeReviewMapper on api.AdminAgeReview {
  AgeReview toEntity() => AgeReview(
    reviewId: reviewId,
    status: switch (status) {
      api.AdminAgeReviewStatus.open => AgeReviewStatus.open,
      api.AdminAgeReviewStatus.refused => AgeReviewStatus.refused,
      api.AdminAgeReviewStatus.allowed => AgeReviewStatus.allowed,
    },
    firstDateOfBirth: firstDateOfBirth,
    attemptedDateOfBirth: attemptedDateOfBirth,
    flaggedUntil: flaggedUntil,
    createdAt: createdAt,
    decidedAt: decidedAt,
    decidedByName: decidedBy?.displayName,
    decisionNote: decisionNote,
  );
}

extension AgeReviewPageMapper on api.AdminAgeReviewPageResponse {
  AgeReviewPage toEntity() => AgeReviewPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
