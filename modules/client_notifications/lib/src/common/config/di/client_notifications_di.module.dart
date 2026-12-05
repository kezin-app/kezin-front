// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_notifications/src/common/config/di/notification_unread_module.dart'
    as _i305;
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_remote_data_source.dart'
    as _i212;
import 'package:client_notifications/src/features/notification_center/data/repositories/local_notification_cache.dart'
    as _i402;
import 'package:client_notifications/src/features/notification_center/data/repositories/notification_repository_impl.dart'
    as _i1015;
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache.dart'
    as _i745;
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart'
    as _i143;
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart'
    as _i841;
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart'
    as _i24;
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart'
    as _i1069;
import 'package:client_notifications/src/features/notification_center/domain/usecases/refresh_notification_badge_use_case.dart'
    as _i845;
import 'package:client_notifications/src/features/notification_center/presentation/blocs/notification_center_bloc.dart'
    as _i677;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientNotificationsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final notificationUnreadModule = _$NotificationUnreadModule();
    gh.lazySingleton<_i811.NotificationUnreadTracker>(
      () => notificationUnreadModule.notificationUnreadTracker(),
    );
    gh.singleton<_i212.NotificationRemoteDataSource>(
      () => _i212.NotificationRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i745.NotificationCache>(
      () => _i402.LocalNotificationCache(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i143.NotificationRepository>(
      () => _i1015.NotificationRepositoryImpl(
        gh<_i212.NotificationRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i24.MarkAllNotificationsReadUseCase>(
      () => _i24.MarkAllNotificationsReadUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i1069.OpenNotificationUseCase>(
      () => _i1069.OpenNotificationUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i845.RefreshNotificationBadgeUseCase>(
      () => _i845.RefreshNotificationBadgeUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i841.LoadNotificationsUseCase>(
      () => _i841.LoadNotificationsUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i745.NotificationCache>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.factoryParam<_i677.NotificationCenterBloc, String, dynamic>(
      (
        userId,
        _,
      ) => _i677.NotificationCenterBloc(
        userId,
        gh<_i841.LoadNotificationsUseCase>(),
        gh<_i1069.OpenNotificationUseCase>(),
        gh<_i24.MarkAllNotificationsReadUseCase>(),
      ),
    );
  }
}

class _$NotificationUnreadModule extends _i305.NotificationUnreadModule {}
