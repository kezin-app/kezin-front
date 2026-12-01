// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_events/src/features/event_editor/data/repositories/local_event_draft_repository.dart'
    as _i514;
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart'
    as _i309;
import 'package:client_events/src/features/event_editor/domain/usecases/discard_event_draft_use_case.dart'
    as _i200;
import 'package:client_events/src/features/event_editor/domain/usecases/open_event_editor_use_case.dart'
    as _i9;
import 'package:client_events/src/features/event_editor/domain/usecases/update_event_draft_use_case.dart'
    as _i675;
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart'
    as _i367;
import 'package:client_events/src/features/event_page/data/api/kezin_event_page_api.dart'
    as _i283;
import 'package:client_events/src/features/event_page/data/datasources/event_page_remote_data_source.dart'
    as _i285;
import 'package:client_events/src/features/event_page/data/di/event_page_api_module.dart'
    as _i989;
import 'package:client_events/src/features/event_page/data/repositories/event_page_repository_impl.dart'
    as _i925;
import 'package:client_events/src/features/event_page/domain/repositories/event_page_repository.dart'
    as _i446;
import 'package:client_events/src/features/event_page/domain/usecases/get_event_page_use_case.dart'
    as _i748;
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart'
    as _i296;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientEventsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final eventPageApiModule = _$EventPageApiModule();
    gh.lazySingleton<_i283.KezinEventPageApi>(
      () => eventPageApiModule.eventPageApi(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i309.EventDraftRepository>(
      () => _i514.LocalEventDraftRepository(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i285.EventPageRemoteDataSource>(
      () => _i285.EventPageRemoteDataSourceImpl(gh<_i283.KezinEventPageApi>()),
    );
    gh.lazySingleton<_i9.OpenEventEditorUseCase>(
      () => _i9.OpenEventEditorUseCase(
        gh<_i309.EventDraftRepository>(),
        gh<_i811.CatalogRepository>(),
      ),
    );
    gh.lazySingleton<_i200.DiscardEventDraftUseCase>(
      () => _i200.DiscardEventDraftUseCase(gh<_i309.EventDraftRepository>()),
    );
    gh.lazySingleton<_i675.UpdateEventDraftUseCase>(
      () => _i675.UpdateEventDraftUseCase(gh<_i309.EventDraftRepository>()),
    );
    gh.factoryParam<_i367.EventEditorBloc, String, dynamic>(
      (
        ownerId,
        _,
      ) => _i367.EventEditorBloc(
        ownerId,
        gh<_i9.OpenEventEditorUseCase>(),
        gh<_i675.UpdateEventDraftUseCase>(),
        gh<_i200.DiscardEventDraftUseCase>(),
      ),
    );
    gh.singleton<_i446.EventPageRepository>(
      () =>
          _i925.EventPageRepositoryImpl(gh<_i285.EventPageRemoteDataSource>()),
    );
    gh.lazySingleton<_i748.GetEventPageUseCase>(
      () => _i748.GetEventPageUseCase(gh<_i446.EventPageRepository>()),
    );
    gh.factoryParam<_i296.EventPageBloc, String, dynamic>(
      (
        eventId,
        _,
      ) => _i296.EventPageBloc(
        eventId,
        gh<_i748.GetEventPageUseCase>(),
      ),
    );
  }
}

class _$EventPageApiModule extends _i989.EventPageApiModule {}
