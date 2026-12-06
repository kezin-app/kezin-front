// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_api/admin_api.dart' as _i35;
import 'package:admin_events/src/common/data/fakes/fake_event_store.dart'
    as _i375;
import 'package:admin_events/src/features/events/data/datasources/attendance_remote_data_source.dart'
    as _i958;
import 'package:admin_events/src/features/events/data/datasources/event_remote_data_source.dart'
    as _i798;
import 'package:admin_events/src/features/events/data/datasources/fake_attendance_remote_data_source.dart'
    as _i960;
import 'package:admin_events/src/features/events/data/datasources/fake_event_remote_data_source.dart'
    as _i170;
import 'package:admin_events/src/features/events/data/repositories/attendance_repository_impl.dart'
    as _i640;
import 'package:admin_events/src/features/events/data/repositories/event_repository_impl.dart'
    as _i13;
import 'package:admin_events/src/features/events/domain/repositories/attendance_repository.dart'
    as _i763;
import 'package:admin_events/src/features/events/domain/repositories/event_repository.dart'
    as _i518;
import 'package:admin_events/src/features/events/domain/usecases/create_attendance_correction_use_case.dart'
    as _i80;
import 'package:admin_events/src/features/events/domain/usecases/get_event_attendance_use_case.dart'
    as _i682;
import 'package:admin_events/src/features/events/domain/usecases/get_event_use_case.dart'
    as _i285;
import 'package:admin_events/src/features/events/domain/usecases/list_events_use_case.dart'
    as _i779;
import 'package:admin_events/src/features/events/presentation/blocs/attendance/attendance_bloc.dart'
    as _i910;
import 'package:admin_events/src/features/events/presentation/blocs/attendance_correction/attendance_correction_bloc.dart'
    as _i761;
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart'
    as _i316;
import 'package:admin_events/src/features/events/presentation/blocs/events/events_bloc.dart'
    as _i485;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

const String _real = 'real';
const String _fake = 'fake';

class AdminEventsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i375.FakeEventStore>(() => _i375.FakeEventStore());
    gh.lazySingleton<_i798.EventRemoteDataSource>(
      () => _i798.EventRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.singleton<_i798.EventRemoteDataSource>(
      () => _i170.FakeEventRemoteDataSource(gh<_i375.FakeEventStore>()),
      registerFor: {_fake},
    );
    gh.singleton<_i958.AttendanceRemoteDataSource>(
      () => _i960.FakeAttendanceRemoteDataSource(
        gh<_i375.FakeEventStore>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
      registerFor: {_fake},
    );
    gh.lazySingleton<_i958.AttendanceRemoteDataSource>(
      () => _i958.AttendanceRemoteDataSourceImpl(gh<_i35.AdminApi>()),
      registerFor: {_real},
    );
    gh.lazySingleton<_i518.EventRepository>(
      () => _i13.EventRepositoryImpl(gh<_i798.EventRemoteDataSource>()),
    );
    gh.lazySingleton<_i285.GetEventUseCase>(
      () => _i285.GetEventUseCase(gh<_i518.EventRepository>()),
    );
    gh.lazySingleton<_i779.ListEventsUseCase>(
      () => _i779.ListEventsUseCase(gh<_i518.EventRepository>()),
    );
    gh.factory<_i485.EventsBloc>(
      () => _i485.EventsBloc(gh<_i779.ListEventsUseCase>()),
    );
    gh.lazySingleton<_i763.AttendanceRepository>(
      () => _i640.AttendanceRepositoryImpl(
        gh<_i958.AttendanceRemoteDataSource>(),
      ),
    );
    gh.factory<_i316.EventBloc>(
      () => _i316.EventBloc(gh<_i285.GetEventUseCase>()),
    );
    gh.lazySingleton<_i80.CreateAttendanceCorrectionUseCase>(
      () => _i80.CreateAttendanceCorrectionUseCase(
        gh<_i763.AttendanceRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.lazySingleton<_i682.GetEventAttendanceUseCase>(
      () => _i682.GetEventAttendanceUseCase(
        gh<_i763.AttendanceRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i910.AttendanceBloc>(
      () => _i910.AttendanceBloc(gh<_i682.GetEventAttendanceUseCase>()),
    );
    gh.factory<_i761.AttendanceCorrectionBloc>(
      () => _i761.AttendanceCorrectionBloc(
        gh<_i80.CreateAttendanceCorrectionUseCase>(),
      ),
    );
  }
}
