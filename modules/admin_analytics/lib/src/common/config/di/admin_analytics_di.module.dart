// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_analytics/src/common/data/repositories/analytics_category_repository_impl.dart'
    as _i307;
import 'package:admin_analytics/src/common/data/services/browser_csv_file_saver.dart'
    as _i542;
import 'package:admin_analytics/src/common/domain/repositories/analytics_category_repository.dart'
    as _i466;
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart'
    as _i559;
import 'package:admin_analytics/src/common/domain/services/csv_file_saver.dart'
    as _i835;
import 'package:admin_analytics/src/common/domain/usecases/list_analytics_categories_use_case.dart'
    as _i327;
import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart'
    as _i264;
import 'package:admin_analytics/src/features/metrics/data/datasources/fake_metrics_remote_data_source.dart'
    as _i49;
import 'package:admin_analytics/src/features/metrics/data/datasources/metrics_remote_data_source.dart'
    as _i1068;
import 'package:admin_analytics/src/features/metrics/data/repositories/metrics_repository_impl.dart'
    as _i452;
import 'package:admin_analytics/src/features/metrics/domain/repositories/metrics_repository.dart'
    as _i826;
import 'package:admin_analytics/src/features/metrics/domain/usecases/export_metrics_use_case.dart'
    as _i144;
import 'package:admin_analytics/src/features/metrics/domain/usecases/get_metrics_use_case.dart'
    as _i68;
import 'package:admin_analytics/src/features/metrics/domain/usecases/list_event_metrics_use_case.dart'
    as _i225;
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics/metrics_bloc.dart'
    as _i285;
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics_export/metrics_export_bloc.dart'
    as _i189;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

class AdminAnalyticsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i835.CsvFileSaver>(
      () => const _i542.BrowserCsvFileSaver(),
    );
    gh.lazySingleton<_i559.AnalyticsAccessGuard>(
      () => _i559.AnalyticsAccessGuard(gh<_i191.AdminStaffSessionContract>()),
    );
    gh.lazySingleton<_i466.AnalyticsCategoryRepository>(
      () => const _i307.AnalyticsCategoryRepositoryImpl(),
    );
    gh.lazySingleton<_i327.ListAnalyticsCategoriesUseCase>(
      () => _i327.ListAnalyticsCategoriesUseCase(
        gh<_i466.AnalyticsCategoryRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.factory<_i264.AnalyticsCategoriesBloc>(
      () => _i264.AnalyticsCategoriesBloc(
        gh<_i327.ListAnalyticsCategoriesUseCase>(),
      ),
    );
    gh.lazySingleton<_i1068.MetricsRemoteDataSource>(
      () => _i49.FakeMetricsRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i826.MetricsRepository>(
      () => _i452.MetricsRepositoryImpl(gh<_i1068.MetricsRemoteDataSource>()),
    );
    gh.lazySingleton<_i144.ExportMetricsUseCase>(
      () => _i144.ExportMetricsUseCase(
        gh<_i826.MetricsRepository>(),
        gh<_i835.CsvFileSaver>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.lazySingleton<_i68.GetMetricsUseCase>(
      () => _i68.GetMetricsUseCase(
        gh<_i826.MetricsRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.lazySingleton<_i225.ListEventMetricsUseCase>(
      () => _i225.ListEventMetricsUseCase(
        gh<_i826.MetricsRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.factory<_i285.MetricsBloc>(
      () => _i285.MetricsBloc(
        gh<_i68.GetMetricsUseCase>(),
        gh<_i225.ListEventMetricsUseCase>(),
      ),
    );
    gh.factory<_i189.MetricsExportBloc>(
      () => _i189.MetricsExportBloc(gh<_i144.ExportMetricsUseCase>()),
    );
  }
}
