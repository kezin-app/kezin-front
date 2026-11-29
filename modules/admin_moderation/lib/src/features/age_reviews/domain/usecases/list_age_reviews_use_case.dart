import 'dart:async';

import 'package:admin_moderation/src/features/age_reviews/domain/analytics/age_review_events.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/entities/age_review.dart';
import 'package:admin_moderation/src/features/age_reviews/domain/repositories/age_review_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class ListAgeReviewsParams extends Equatable {
  const ListAgeReviewsParams({this.page = 1, this.status});

  final int page;
  final AgeReviewStatus? status;

  @override
  List<Object?> get props => [page, status];
}

/// Lists the re-registration attempts with another date of birth (BRQ-01
/// A14, AC10; BRQ-13 A7) and works out what the signed-in role may do:
/// Support reads only (BRQ-13 4.2). The server stays the authority: a `403`
/// comes back as a failure.
@lazySingleton
class ListAgeReviewsUseCase
    extends UseCase<AgeReviewPage, ListAgeReviewsParams> {
  ListAgeReviewsUseCase(this._repository, this._session);

  final AgeReviewRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<AgeReviewPage> call(ListAgeReviewsParams params) async {
    final result = await _repository.list(
      page: params.page < 1 ? 1 : params.page,
      status: params.status,
    );
    return result.fold(
      (failure) {
        unawaited(
          Analytics.track(
            AgeReviewUseCaseEvent.failure(
              'list',
              properties: {
                AnalyticsPropertyKeys.failureType: failure.details?.type.name,
                AnalyticsPropertyKeys.failureSource: failure.source,
              },
            ),
          ),
        );
        return Left(failure);
      },
      (page) {
        final staff = _session.currentStaff;
        final canDecide = staff != null && staff.role != AdminStaffRole.support;
        unawaited(
          Analytics.track(
            AgeReviewUseCaseEvent.success(
              'list',
              properties: {'items': page.items.length, 'can_decide': canDecide},
            ),
          ),
        );
        return Right(page.withCanDecide(canDecide: canDecide));
      },
    );
  }
}
