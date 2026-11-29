import 'package:admin_api/admin_api.dart';

/// `admin_users_list_age_reviews` and `admin_users_decide_age_review`:
/// answers with the generated client's types or throws what it throws (a
/// `DioException`).
abstract class AgeReviewRemoteDataSource {
  Future<AdminAgeReviewPageResponse> list({
    required int pageNumber,
    required int limit,
    AdminUsersListAgeReviewsStatus? status,
  });

  Future<AdminAgeReview> decide({
    required String reviewId,
    required AdminAgeReviewDecisionRequest body,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered yet:
/// the users backend does not serve age reviews, so
/// `FakeAgeReviewRemoteDataSource` serves [AgeReviewRemoteDataSource]. When
/// the backend exists, register this one
/// (`@Singleton(as: AgeReviewRemoteDataSource)`) and drop the fake.
class AgeReviewRemoteDataSourceImpl implements AgeReviewRemoteDataSource {
  AgeReviewRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  @override
  Future<AdminAgeReviewPageResponse> list({
    required int pageNumber,
    required int limit,
    AdminUsersListAgeReviewsStatus? status,
  }) => _api.adminUsers.adminUsersListAgeReviews(
    pageNumber: pageNumber,
    limit: limit,
    status: status,
  );

  @override
  Future<AdminAgeReview> decide({
    required String reviewId,
    required AdminAgeReviewDecisionRequest body,
  }) => _api.adminUsers.adminUsersDecideAgeReview(
    reviewId: reviewId,
    body: body,
  );
}
