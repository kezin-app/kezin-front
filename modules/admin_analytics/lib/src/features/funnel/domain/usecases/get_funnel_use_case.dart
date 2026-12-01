import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/funnel/domain/repositories/funnel_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class GetFunnelParams extends Equatable {
  const GetFunnelParams({
    required this.period,
    this.filters = const FunnelFilters(),
  });

  final AnalyticsPeriod period;
  final FunnelFilters filters;

  @override
  List<Object?> get props => [period, filters];
}

/// Reads the view, join, confirm and attend counters of a period per day and
/// in total (BRQ-14 S4, R13; BRQ-13 R14). Counters, not people: nothing here
/// follows a user. Not for Support (Q-ADMIN-SUPPORT-1).
@lazySingleton
class GetFunnelUseCase extends UseCase<Funnel, GetFunnelParams> {
  GetFunnelUseCase(this._repository, this._guard);

  final FunnelRepository _repository;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<Funnel> call(GetFunnelParams params) async {
    final source = '$runtimeType.call';
    final access = _guard.check(source);
    final invalid = _guard.checkPeriod(source, params.period);
    final result = await access.fold<FutureEither<Funnel>>(
      (failure) async => Left(failure),
      (granted) async {
        if (invalid != null) return Left(invalid);
        final funnel = await _repository.getFunnel(
          period: params.period,
          filters: params.filters,
        );
        return funnel.map(
          (value) => Funnel(
            totals: value.totals,
            days: value.days,
            access: granted,
          ),
        );
      },
    );
    AdminAnalyticsUseCaseEvent.track(
      'get_funnel',
      result.fold((failure) => failure, (_) => null),
      properties: {'days': result.fold((_) => 0, (f) => f.days.length)},
    );
    return result;
  }
}
