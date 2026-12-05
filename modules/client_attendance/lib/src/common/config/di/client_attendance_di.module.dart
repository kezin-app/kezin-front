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
import 'package:client_attendance/src/common/data/repositories/attendance_count_reader_impl.dart'
    as _i189;
import 'package:client_attendance/src/common/data/repositories/attendance_repository_impl.dart'
    as _i715;
import 'package:client_attendance/src/common/data/repositories/local_pending_scan_repository.dart'
    as _i874;
import 'package:client_attendance/src/common/data/services/uuid_id_generator.dart'
    as _i895;
import 'package:client_attendance/src/common/domain/repositories/attendance_repository.dart'
    as _i998;
import 'package:client_attendance/src/common/domain/repositories/pending_scan_repository.dart'
    as _i622;
import 'package:client_attendance/src/common/domain/services/id_generator.dart'
    as _i885;
import 'package:client_attendance/src/features/check_off/domain/usecases/load_roster_use_case.dart'
    as _i896;
import 'package:client_attendance/src/features/check_off/domain/usecases/save_check_off_use_case.dart'
    as _i178;
import 'package:client_attendance/src/features/check_off/presentation/blocs/check_off/check_off_bloc.dart'
    as _i407;
import 'package:client_attendance/src/features/event_qr/domain/usecases/get_event_qr_use_case.dart'
    as _i730;
import 'package:client_attendance/src/features/event_qr/presentation/blocs/event_qr/event_qr_bloc.dart'
    as _i601;
import 'package:client_attendance/src/features/scanner/domain/usecases/flush_pending_scans_use_case.dart'
    as _i249;
import 'package:client_attendance/src/features/scanner/domain/usecases/join_and_check_in_use_case.dart'
    as _i808;
import 'package:client_attendance/src/features/scanner/domain/usecases/submit_scan_use_case.dart'
    as _i451;
import 'package:client_attendance/src/features/scanner/presentation/blocs/scanner/scanner_bloc.dart'
    as _i565;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientAttendancePackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final attendanceApiModule = _$AttendanceApiModule();
    gh.singleton<_i885.IdGenerator>(() => const _i895.UuidIdGenerator());
    gh.lazySingleton<_i626.KezinAttendanceApi>(
      () => attendanceApiModule.attendanceApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i622.PendingScanRepository>(
      () => _i874.LocalPendingScanRepository(gh<_i494.LocalStorage>()),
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
    gh.lazySingleton<_i249.FlushPendingScansUseCase>(
      () => _i249.FlushPendingScansUseCase(
        gh<_i998.AttendanceRepository>(),
        gh<_i622.PendingScanRepository>(),
      ),
    );
    gh.lazySingleton<_i896.LoadRosterUseCase>(
      () => _i896.LoadRosterUseCase(gh<_i998.AttendanceRepository>()),
    );
    gh.lazySingleton<_i178.SaveCheckOffUseCase>(
      () => _i178.SaveCheckOffUseCase(gh<_i998.AttendanceRepository>()),
    );
    gh.lazySingleton<_i730.GetEventQrUseCase>(
      () => _i730.GetEventQrUseCase(gh<_i998.AttendanceRepository>()),
    );
    gh.singleton<_i811.AttendanceCountReader>(
      () => _i189.AttendanceCountReaderImpl(gh<_i998.AttendanceRepository>()),
    );
    gh.lazySingleton<_i451.SubmitScanUseCase>(
      () => _i451.SubmitScanUseCase(
        gh<_i998.AttendanceRepository>(),
        gh<_i622.PendingScanRepository>(),
        gh<_i885.IdGenerator>(),
      ),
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
    gh.lazySingleton<_i808.JoinAndCheckInUseCase>(
      () => _i808.JoinAndCheckInUseCase(
        gh<_i998.AttendanceRepository>(),
        gh<_i885.IdGenerator>(),
      ),
    );
    gh.factoryParam<_i565.ScannerBloc, String, String>(
      (
        eventId,
        userId,
      ) => _i565.ScannerBloc(
        eventId,
        userId,
        gh<_i451.SubmitScanUseCase>(),
        gh<_i808.JoinAndCheckInUseCase>(),
      ),
    );
    gh.factoryParam<_i407.CheckOffBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i407.CheckOffBloc(
        eventId,
        gh<_i896.LoadRosterUseCase>(),
        gh<_i178.SaveCheckOffUseCase>(),
      ),
    );
  }
}

class _$AttendanceApiModule extends _i420.AttendanceApiModule {}
