import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/age_reviews/data/datasources/age_review_remote_data_source.dart';
import 'package:admin_moderation/src/features/age_reviews/data/mappers/age_review_mapper.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/repositories/age_review_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AgeReviewRepository)
class AgeReviewRepositoryImpl implements AgeReviewRepository {
  AgeReviewRepositoryImpl(this._remoteDataSource);

  final AgeReviewRemoteDataSource _remoteDataSource;

  @override
  FutureEither<AgeReviewPage> list({
    required int page,
    AgeReviewStatus? status,
  }) async {
    final source = '$runtimeType.list';
    try {
      final response = await _remoteDataSource.list(
        pageNumber: page,
        limit: AgeReviewRules.pageSize,
        status: switch (status) {
          AgeReviewStatus.open => api.AdminUsersListAgeReviewsStatus.open,
          AgeReviewStatus.refused => api.AdminUsersListAgeReviewsStatus.refused,
          AgeReviewStatus.allowed => api.AdminUsersListAgeReviewsStatus.allowed,
          null => null,
        },
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<AgeReview> decide(AgeReviewDecisionRequest request) async {
    final source = '$runtimeType.decide';
    try {
      final response = await _remoteDataSource.decide(
        reviewId: request.reviewId,
        body: api.AdminAgeReviewDecisionRequest(
          decision: switch (request.decision) {
            AgeReviewDecision.refused =>
              api.AdminAgeReviewDecisionRequestDecision.refused,
            AgeReviewDecision.allowed =>
              api.AdminAgeReviewDecisionRequestDecision.allowed,
          },
          note: request.note,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
