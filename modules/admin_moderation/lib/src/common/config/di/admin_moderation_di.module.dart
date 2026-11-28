// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:admin_moderation/src/features/queue/data/datasources/fake_queue_remote_data_source.dart'
    as _i594;
import 'package:admin_moderation/src/features/queue/data/datasources/queue_remote_data_source.dart'
    as _i928;
import 'package:admin_moderation/src/features/queue/data/repositories/queue_repository_impl.dart'
    as _i63;
import 'package:admin_moderation/src/features/queue/domain/repositories/queue_repository.dart'
    as _i798;
import 'package:admin_moderation/src/features/queue/domain/usecases/get_queue_use_case.dart'
    as _i134;
import 'package:admin_moderation/src/features/queue/presentation/blocs/queue/queue_bloc.dart'
    as _i213;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/admin_navigation.dart' as _i191;

class AdminModerationPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.singleton<_i928.QueueRemoteDataSource>(
      () => _i594.FakeQueueRemoteDataSource(),
    );
    gh.lazySingleton<_i798.QueueRepository>(
      () => _i63.QueueRepositoryImpl(gh<_i928.QueueRemoteDataSource>()),
    );
    gh.lazySingleton<_i134.GetQueueUseCase>(
      () => _i134.GetQueueUseCase(
        gh<_i798.QueueRepository>(),
        gh<_i191.AdminStaffSessionContract>(),
      ),
    );
    gh.factory<_i213.QueueBloc>(
      () => _i213.QueueBloc(gh<_i134.GetQueueUseCase>()),
    );
  }
}
