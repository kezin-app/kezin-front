// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_feed/src/features/onboarding/domain/usecases/finish_onboarding_use_case.dart'
    as _i70;
import 'package:client_feed/src/features/onboarding/domain/usecases/load_onboarding_use_case.dart'
    as _i317;
import 'package:client_feed/src/features/onboarding/domain/usecases/should_show_onboarding_use_case.dart'
    as _i206;
import 'package:client_feed/src/features/onboarding/presentation/blocs/onboarding/onboarding_bloc.dart'
    as _i346;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientFeedPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i317.LoadOnboardingUseCase>(
      () => _i317.LoadOnboardingUseCase(
        gh<_i811.CatalogRepository>(),
        gh<_i811.GuestChoicesStore>(),
      ),
    );
    gh.lazySingleton<_i70.FinishOnboardingUseCase>(
      () => _i70.FinishOnboardingUseCase(gh<_i811.GuestChoicesStore>()),
    );
    gh.lazySingleton<_i206.ShouldShowOnboardingUseCase>(
      () => _i206.ShouldShowOnboardingUseCase(gh<_i811.GuestChoicesStore>()),
    );
    gh.factory<_i346.OnboardingBloc>(
      () => _i346.OnboardingBloc(
        gh<_i317.LoadOnboardingUseCase>(),
        gh<_i70.FinishOnboardingUseCase>(),
      ),
    );
  }
}
