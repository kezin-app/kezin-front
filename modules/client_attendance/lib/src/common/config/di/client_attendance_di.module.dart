// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_attendance/src/common/attendance/data/api/kezin_attendance_api.dart'
    as _i626;
import 'package:client_attendance/src/common/data/datasources/attendance_remote_data_source.dart'
    as _i813;
import 'package:client_attendance/src/common/data/di/attendance_api_module.dart'
    as _i420;
import 'package:client_attendance/src/common/data/repositories/attendance_repository_impl.dart'
    as _i715;
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart'
    as _i998;
import 'package:client_attendance/src/features/event_qr/domain/usecases/get_event_qr_use_case.dart'
    as _i730;
import 'package:client_attendance/src/features/event_qr/presentation/blocs/event_qr/event_qr_bloc.dart'
    as _i601;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;

class ClientAttendancePackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final attendanceApiModule = _$AttendanceApiModule();
    gh.lazySingleton<_i626.KezinAttendanceApi>(
      () => attendanceApiModule.attendanceApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i813.AttendanceRemoteDataSource>(
      () =>
          _i813.AttendanceRemoteDataSourceImpl(gh<_i626.KezinAttendanceApi>()),
    );
    gh.singleton<_i998.AttendanceRepository>(
      () => _i715.AttendanceRepositoryImpl(
        gh<_i813.AttendanceRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i730.GetEventQrUseCase>(
      () => _i730.GetEventQrUseCase(gh<_i998.AttendanceRepository>()),
    );
    gh.factoryParam<_i601.EventQrBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i601.EventQrBloc(
        eventId,
        gh<_i730.GetEventQrUseCase>(),
      ),
    );
  }
}

class _$AttendanceApiModule extends _i420.AttendanceApiModule {}
