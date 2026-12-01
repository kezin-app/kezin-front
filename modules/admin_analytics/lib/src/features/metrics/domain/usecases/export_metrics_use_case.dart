import 'package:admin_analytics/src/common/domain/analytics/admin_analytics_events.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/common/domain/services/csv_file_saver.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/metrics/domain/repositories/metrics_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Exports one block of the metrics as CSV with the period and filters on
/// screen and hands the file to the browser (BRQ-13 S8 step 5, R11, R14).
/// Admin only: a moderator is refused without a request. The server audits
/// the export.
@lazySingleton
class ExportMetricsUseCase extends UseCase<AnalyticsCsv, MetricsExportRequest> {
  ExportMetricsUseCase(this._repository, this._saver, this._guard);

  final MetricsRepository _repository;
  final CsvFileSaver _saver;
  final AnalyticsAccessGuard _guard;

  @override
  FutureEither<AnalyticsCsv> call(MetricsExportRequest params) async {
    final source = '$runtimeType.call';
    final refused = _guard
        .check(source, export: true)
        .fold<Failure?>((failure) => failure, (_) => null);
    if (refused != null) return Left(refused);
    final result = await _repository.exportCsv(params);
    final saved = await result.fold<FutureEither<AnalyticsCsv>>(
      (failure) async => Left(failure),
      (content) async {
        final csv = AnalyticsCsv(
          fileName: fileNameOf(params),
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
      'export_metrics',
      saved.fold((failure) => failure, (_) => null),
      properties: {'block': params.block.name},
    );
    return saved;
  }

  /// `kezin-metrics-weekly-2026-11-01_2026-11-28.csv`.
  static String fileNameOf(MetricsExportRequest request) =>
      'kezin-metrics-${request.block.name}-${request.from}_${request.to}.csv';
}
