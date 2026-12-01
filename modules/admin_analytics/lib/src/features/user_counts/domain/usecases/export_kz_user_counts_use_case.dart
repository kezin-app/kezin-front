import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/common/domain/services/csv_file_saver.dart';
import 'package:admin_analytics/src/features/user_counts/domain/repositories/user_counts_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Exports the daily counts as the CSV a regulator asks for: dates and
/// counts only (BRQ-13 S4 step 3, AC10, R11). Admin only; the server audits
/// the export.
@lazySingleton
class ExportKzUserCountsUseCase extends UseCase<AnalyticsCsv, AnalyticsPeriod> {
  ExportKzUserCountsUseCase(this._repository, this._saver, this._guard);

  final UserCountsRepository _repository;
  final CsvFileSaver _saver;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<AnalyticsCsv> call(AnalyticsPeriod params) async {
    final source = '$runtimeType.call';
    final refused =
        _guard
            .check(source, export: true, userCounts: true)
            .fold<Failure?>((failure) => failure, (_) => null) ??
        _guard.checkPeriod(source, params);
    if (refused != null) return Left(refused);
    final result = await _repository.exportCsv(params);
    final saved = await result.fold<FutureEither<AnalyticsCsv>>(
      (failure) async => Left(failure),
      (content) async {
        final csv = AnalyticsCsv(
          fileName:
              'kezin-users-kazakhstan-'
              '${params.fromParam}_${params.toParam}.csv',
          content: content,
        );
        try {
          await _saver.save(csv);
          return Right(csv);
        } on Object {
          return Left(UnknownFailure(source: source));
        }
      },
    );
    AdminAnalyticsUseCaseEvent.track(
      'export_kz_user_counts',
      saved.fold((failure) => failure, (_) => null),
    );
    return saved;
  }
}
