import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/age_reviews/domain/analytics/age_review_events.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/repositories/age_review_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Decides a re-registration attempt with another date of birth: "Keep
/// refusal" keeps the 30-day flag, "Allow registration" lifts it (BRQ-01 A14,
/// AC10; Q-USERS-1). The note is required, 5 to 500 characters, and is
/// refused before any request as `VALIDATION_ERROR`. Support is read-only:
/// with that role (or nobody signed in) it makes no request and fails as
/// forbidden. The decision is the server's to audit and cannot be edited
/// (BRQ-13 R6).
@lazySingleton
class DecideAgeReviewUseCase
    extends UseCase<AgeReview, AgeReviewDecisionRequest> {
  DecideAgeReviewUseCase(this._repository, this._session);

  final AgeReviewRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AgeReview> call(AgeReviewDecisionRequest params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    if (staff.role == AdminStaffRole.support) {
      return Left(_failure(source, 403, 'FORBIDDEN'));
    }
    final note = params.note.trim();
    if (note.length < AgeReviewRules.noteMinLength ||
        note.length > AgeReviewRules.noteMaxLength) {
      return Left(_failure(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.decide(
      AgeReviewDecisionRequest(
        reviewId: params.reviewId,
        decision: params.decision,
        note: note,
      ),
    );
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => AgeReviewUseCaseEvent.failure(
            'decide',
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (_) => AgeReviewUseCaseEvent.success(
            'decide',
            properties: {'decision': params.decision.name},
          ),
        ),
      ),
    );
    return result;
  }

  AdminApiFailure _failure(String source, int status, String code) =>
      AdminApiFailure(
        source: source,
        statusCode: status,
        errorCode: code,
        details: FailureDetails(statusCode: status),
      );
}
