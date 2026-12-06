// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_analytics/src/common/data/datasources/analytics_category_remote_data_source.dart'
    as _i504;
import 'package:admin_analytics/src/common/data/datasources/fake_analytics_category_remote_data_source.dart'
    as _i471;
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
import 'package:admin_analytics/src/features/funnel/data/datasources/fake_funnel_remote_data_source.dart'
    as _i1039;
import 'package:admin_analytics/src/features/funnel/data/datasources/funnel_remote_data_source.dart'
    as _i552;
import 'package:admin_analytics/src/features/funnel/data/repositories/funnel_repository_impl.dart'
    as _i319;
import 'package:admin_analytics/src/features/funnel/domain/repositories/funnel_repository.dart'
    as _i936;
import 'package:admin_analytics/src/features/funnel/domain/usecases/get_funnel_use_case.dart'
    as _i1037;
import 'package:admin_analytics/src/features/funnel/domain/usecases/list_counters_use_case.dart'
    as _i73;
import 'package:admin_analytics/src/features/funnel/presentation/blocs/counters/counters_bloc.dart'
    as _i368;
import 'package:admin_analytics/src/features/funnel/presentation/blocs/funnel/funnel_bloc.dart'
    as _i749;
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
import 'package:admin_analytics/src/features/user_counts/data/datasources/fake_user_counts_remote_data_source.dart'
    as _i752;
import 'package:admin_analytics/src/features/user_counts/data/datasources/user_counts_remote_data_source.dart'
    as _i586;
import 'package:admin_analytics/src/features/user_counts/data/repositories/user_counts_repository_impl.dart'
    as _i918;
import 'package:admin_analytics/src/features/user_counts/domain/repositories/user_counts_repository.dart'
    as _i663;
import 'package:admin_analytics/src/features/user_counts/domain/usecases/export_kz_user_counts_use_case.dart'
    as _i468;
import 'package:admin_analytics/src/features/user_counts/domain/usecases/get_kz_user_count_summary_use_case.dart'
    as _i414;
import 'package:admin_analytics/src/features/user_counts/domain/usecases/list_kz_user_counts_use_case.dart'
    as _i1026;
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/daily_counts/kz_daily_counts_bloc.dart'
    as _i933;
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/summary/kz_user_count_summary_bloc.dart'
    as _i1012;
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/user_counts_export/kz_user_counts_export_bloc.dart'
    as _i945;
import 'package:admin_api/admin_api.dart' as _i35;
import 'package:dio/dio.dart' as _i361;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

const String _fake = 'fake';
const String _real = 'real';

class AdminAnalyticsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i835.CsvFileSaver>(
      () => const _i542.BrowserCsvFileSaver(),
    );
    gh.lazySingleton<_i1068.MetricsRemoteDataSource>(
      () => _i49.FakeMetricsRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i586.UserCountsRemoteDataSource>(
      () => _i752.FakeUserCountsRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i552.FunnelRemoteDataSource>(
      () => _i1039.FakeFunnelRemoteDataSource(
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i1068.MetricsRemoteDataSource>(
      () => _i1068.MetricsRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i552.FunnelRemoteDataSource>(
      () => _i552.FunnelRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i586.UserCountsRemoteDataSource>(
      () => _i586.UserCountsRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i504.AnalyticsCategoryRemoteDataSource>(
      () => const _i471.FakeAnalyticsCategoryRemoteDataSource(),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i504.AnalyticsCategoryRemoteDataSource>(
      () => _i504.AnalyticsCategoryRemoteDataSourceImpl(
        gh<_i361.Dio>(instanceName: 'adminApiDio'),
      ),
      registerFor: {_real},
    );
    gh.lazySingleton<_i559.AnalyticsAccessGuard>(
      () => _i559.AnalyticsAccessGuard(gh<_i191.AdminStaffSessionContract>()),
    );
    gh.lazySingleton<_i826.MetricsRepository>(
      () => _i452.MetricsRepositoryImpl(gh<_i1068.MetricsRemoteDataSource>()),
    );
    gh.lazySingleton<_i466.AnalyticsCategoryRepository>(
      () => _i307.AnalyticsCategoryRepositoryImpl(
        gh<_i504.AnalyticsCategoryRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i663.UserCountsRepository>(
      () => _i918.UserCountsRepositoryImpl(
        gh<_i586.UserCountsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i936.FunnelRepository>(
      () => _i319.FunnelRepositoryImpl(gh<_i552.FunnelRemoteDataSource>()),
    );
    gh.lazySingleton<_i327.ListAnalyticsCategoriesUseCase>(
      () => _i327.ListAnalyticsCategoriesUseCase(
        gh<_i466.AnalyticsCategoryRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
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
    gh.lazySingleton<_i1037.GetFunnelUseCase>(
      () => _i1037.GetFunnelUseCase(
        gh<_i936.FunnelRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.lazySingleton<_i73.ListCountersUseCase>(
      () => _i73.ListCountersUseCase(
        gh<_i936.FunnelRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.factory<_i264.AnalyticsCategoriesBloc>(
      () => _i264.AnalyticsCategoriesBloc(
        gh<_i327.ListAnalyticsCategoriesUseCase>(),
      ),
    );
    gh.factory<_i749.FunnelBloc>(
      () => _i749.FunnelBloc(gh<_i1037.GetFunnelUseCase>()),
    );
    gh.factory<_i368.CountersBloc>(
      () => _i368.CountersBloc(gh<_i73.ListCountersUseCase>()),
    );
    gh.lazySingleton<_i468.ExportKzUserCountsUseCase>(
      () => _i468.ExportKzUserCountsUseCase(
        gh<_i663.UserCountsRepository>(),
        gh<_i835.CsvFileSaver>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.lazySingleton<_i414.GetKzUserCountSummaryUseCase>(
      () => _i414.GetKzUserCountSummaryUseCase(
        gh<_i663.UserCountsRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.lazySingleton<_i1026.ListKzUserCountsUseCase>(
      () => _i1026.ListKzUserCountsUseCase(
        gh<_i663.UserCountsRepository>(),
        gh<_i559.AnalyticsAccessGuard>(),
      ),
    );
    gh.factory<_i1012.KzUserCountSummaryBloc>(
      () => _i1012.KzUserCountSummaryBloc(
        gh<_i414.GetKzUserCountSummaryUseCase>(),
      ),
    );
    gh.factory<_i285.MetricsBloc>(
      () => _i285.MetricsBloc(
        gh<_i68.GetMetricsUseCase>(),
        gh<_i225.ListEventMetricsUseCase>(),
      ),
    );
    gh.factory<_i945.KzUserCountsExportBloc>(
      () => _i945.KzUserCountsExportBloc(gh<_i468.ExportKzUserCountsUseCase>()),
    );
    gh.factory<_i189.MetricsExportBloc>(
      () => _i189.MetricsExportBloc(gh<_i144.ExportMetricsUseCase>()),
    );
    gh.factory<_i933.KzDailyCountsBloc>(
      () => _i933.KzDailyCountsBloc(gh<_i1026.ListKzUserCountsUseCase>()),
    );
  }
}
