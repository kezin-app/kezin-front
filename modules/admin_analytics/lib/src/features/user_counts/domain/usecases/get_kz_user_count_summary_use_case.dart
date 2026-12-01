import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/domain/repositories/user_counts_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads the regulator dashboard of users from Kazakhstan (BRQ-13 S4 step 2,
/// A13, R9, AC10). Admin only: a moderator is refused without a request.
@lazySingleton
class GetKzUserCountSummaryUseCase
    extends UseCase<KzUserCountOverview, NoParams> {
  GetKzUserCountSummaryUseCase(this._repository, this._guard);

  final UserCountsRepository _repository;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<KzUserCountOverview> call(NoParams params) async {
    final access = _guard.check('$runtimeType.call', userCounts: true);
    final result = await access.fold<FutureEither<KzUserCountOverview>>(
      (failure) async => Left(failure),
      (granted) async {
        final summary = await _repository.getSummary();
        return summary.map(
          (value) => KzUserCountOverview(summary: value, access: granted),
        );
      },
    );
    AdminAnalyticsUseCaseEvent.track(
      'get_kz_user_count_summary',
      result.fold((failure) => failure, (_) => null),
      properties: {
        'threshold_exceeded': result.fold(
          (_) => false,
          (o) => o.summary.thresholdExceeded,
        ),
      },
    );
    return result;
  }
}
