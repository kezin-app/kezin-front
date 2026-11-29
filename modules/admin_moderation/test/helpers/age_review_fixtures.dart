import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';

import 'queue_fixtures.dart';

AgeReview ageReview({
  String id = 'age-review-1',
  AgeReviewStatus status = AgeReviewStatus.open,
  String? first = '2010-03-14',
  String? attempted = '1999-03-14',
  String? decidedBy,
  String? note,
}) => AgeReview(
  reviewId: id,
  status: status,
  firstDateOfBirth: first,
  attemptedDateOfBirth: attempted,
  flaggedUntil: fixtureNow.add(const Duration(days: 20)),
  createdAt: fixtureNow.subtract(const Duration(hours: 3)),
  decidedAt: decidedBy == null
      ? null
      : fixtureNow.subtract(const Duration(hours: 1)),
  decidedByName: decidedBy,
  decisionNote: note,
);

AgeReviewPage ageReviewPage(
  List<AgeReview> items, {
  int page = 1,
  int totalPages = 1,
  bool canDecide = true,
}) => AgeReviewPage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: items.length,
  canDecide: canDecide,
);
