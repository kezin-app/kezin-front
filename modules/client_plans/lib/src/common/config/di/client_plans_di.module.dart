// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_plans/src/common/plans/data/api/kezin_plans_api.dart'
    as _i569;
import 'package:client_plans/src/features/my_events/data/datasources/plans_remote_data_source.dart'
    as _i937;
import 'package:client_plans/src/features/my_events/data/datasources/saved_events_remote_data_source.dart'
    as _i557;
import 'package:client_plans/src/features/my_events/data/di/plans_api_module.dart'
    as _i921;
import 'package:client_plans/src/features/my_events/data/repositories/plans_repository_impl.dart'
    as _i726;
import 'package:client_plans/src/features/my_events/data/repositories/saved_events_repository_impl.dart'
    as _i634;
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart'
    as _i362;
import 'package:client_plans/src/features/my_events/domain/repositories/plans_repository.dart'
    as _i312;
import 'package:client_plans/src/features/my_events/domain/repositories/saved_events_repository.dart'
    as _i796;
import 'package:client_plans/src/features/my_events/domain/usecases/load_my_events_use_case.dart'
    as _i411;
import 'package:client_plans/src/features/my_events/domain/usecases/load_saved_events_use_case.dart'
    as _i531;
import 'package:client_plans/src/features/my_events/domain/usecases/set_event_saved_use_case.dart'
    as _i349;
import 'package:client_plans/src/features/my_events/presentation/blocs/my_events_list/my_events_list_bloc.dart'
    as _i568;
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart'
    as _i946;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientPlansPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final plansApiModule = _$PlansApiModule();
    gh.lazySingleton<_i569.KezinPlansApi>(
      () => plansApiModule.plansApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i557.SavedEventsRemoteDataSource>(
      () => _i557.SavedEventsRemoteDataSourceImpl(gh<_i569.KezinPlansApi>()),
    );
    gh.singleton<_i937.PlansRemoteDataSource>(
      () => _i937.PlansRemoteDataSourceImpl(gh<_i569.KezinPlansApi>()),
    );
    gh.singleton<_i312.PlansRepository>(
      () => _i726.PlansRepositoryImpl(gh<_i937.PlansRemoteDataSource>()),
    );
    gh.singleton<_i796.SavedEventsRepository>(
      () => _i634.SavedEventsRepositoryImpl(
        gh<_i557.SavedEventsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i411.LoadMyEventsUseCase>(
      () => _i411.LoadMyEventsUseCase(
        gh<_i312.PlansRepository>(),
        gh<_i811.MyEventDraftsSource>(),
      ),
    );
    gh.lazySingleton<_i531.LoadSavedEventsUseCase>(
      () => _i531.LoadSavedEventsUseCase(gh<_i796.SavedEventsRepository>()),
    );
    gh.lazySingleton<_i349.SetEventSavedUseCase>(
      () => _i349.SetEventSavedUseCase(gh<_i796.SavedEventsRepository>()),
    );
    gh.factoryParam<_i568.MyEventsListBloc, _i362.PlanSection, String>(
      (
        section,
        ownerId,
      ) => _i568.MyEventsListBloc(
        section,
        ownerId,
        gh<_i411.LoadMyEventsUseCase>(),
      ),
    );
    gh.factory<_i946.SavedEventsBloc>(
      () => _i946.SavedEventsBloc(
        gh<_i531.LoadSavedEventsUseCase>(),
        gh<_i349.SetEventSavedUseCase>(),
      ),
    );
  }
}

class _$PlansApiModule extends _i921.PlansApiModule {}
