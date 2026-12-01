// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_events/src/features/events/data/datasources/event_remote_data_source.dart'
    as _i798;
import 'package:admin_events/src/features/events/data/datasources/fake_event_remote_data_source.dart'
    as _i170;
import 'package:admin_events/src/features/events/data/repositories/event_repository_impl.dart'
    as _i13;
import 'package:admin_events/src/features/events/domain/repositories/event_repository.dart'
    as _i518;
import 'package:admin_events/src/features/events/domain/usecases/get_event_use_case.dart'
    as _i285;
import 'package:admin_events/src/features/events/domain/usecases/list_events_use_case.dart'
    as _i779;
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart'
    as _i316;
import 'package:admin_events/src/features/events/presentation/blocs/events/events_bloc.dart'
    as _i485;
import 'package:injectable/injectable.dart' as _i526;

class AdminEventsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i798.EventRemoteDataSource>(
      () => _i170.FakeEventRemoteDataSource(),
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
    gh.factory<_i316.EventBloc>(
      () => _i316.EventBloc(gh<_i285.GetEventUseCase>()),
    );
  }
}
