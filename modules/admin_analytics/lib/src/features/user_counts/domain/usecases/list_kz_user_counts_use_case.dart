import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_analytics/src/features/user_counts/domain/repositories/user_counts_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListKzUserCountsParams extends Equatable {
  const ListKzUserCountsParams({required this.period, this.page = 1});

  final AnalyticsPeriod period;

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [period, page];
}

/// Lists the daily counts of users from Kazakhstan of a period (BRQ-13 S4
/// step 1). Admin only.
@lazySingleton
class ListKzUserCountsUseCase
    extends UseCase<KzDailyCountPage, ListKzUserCountsParams> {
  ListKzUserCountsUseCase(this._repository, this._guard);

  final UserCountsRepository _repository;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<KzDailyCountPage> call(ListKzUserCountsParams params) async {
    final source = '$runtimeType.call';
    final refused =
        _guard
            .check(source, userCounts: true)
            .fold<Failure?>((failure) => failure, (_) => null) ??
        _guard.checkPeriod(source, params.period);
    if (refused != null) return Left(refused);
    final result = await _repository.listDailyCounts(
      period: params.period,
      page: params.page < 1 ? 1 : params.page,
    );
    AdminAnalyticsUseCaseEvent.track(
      'list_kz_user_counts',
      result.fold((failure) => failure, (_) => null),
      properties: {'items': result.fold((_) => 0, (p) => p.items.length)},
    );
    return result;
  }
}
