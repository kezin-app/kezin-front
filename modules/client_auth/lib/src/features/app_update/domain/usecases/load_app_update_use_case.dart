import 'dart:async';

import 'package:client_auth/src/features/app_update/domain/analytics/app_update_events.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_version_gate.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_store.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Decides what to show about the app version (BRQ-01 S9, R15, A23).
///
/// The server's `update` is trusted. An answer is reused for [freshness]
/// (the 5 minute cache of `app_configs_get_config`, D6), and calls made
/// while one request runs share it. An optional update the user dismissed
/// for this very `latest_version` reads as [AppUpdate.none]; a newer
/// version shows again (A23). A failed request is a failure: the caller
/// keeps what it shows.
@lazySingleton
class LoadAppUpdateUseCase extends UseCase<AppUpdate, NoParams> {
  LoadAppUpdateUseCase(this._config, this._dismissal);

  /// How long an answer is reused.
  static const freshness = Duration(minutes: 5);

  final AppConfigRepository _config;
  final AppUpdateDismissalStore _dismissal;

  AppVersionGate? _gate;
  DateTime? _fetchedAt;
  Future<Either<Failure, AppVersionGate?>>? _inFlight;

  @override
  FutureEither<AppUpdate> call(NoParams params) async {
    try {
      final fetched = await _gateOrFetch();
      return await fetched.fold<FutureEither<AppUpdate>>(
        (failure) async => _failed(failure),
        (gate) async => Right(await _decide(gate)),
      );
    } on Object {
      // A repository must not throw; if one does, nothing is shown.
      return _failed(UnknownFailure(source: '$runtimeType'));
    }
  }

  Future<Either<Failure, AppVersionGate?>> _gateOrFetch() {
    final fetchedAt = _fetchedAt;
    if (fetchedAt != null) {
      final age = clock.now().difference(fetchedAt);
      if (!age.isNegative && age < freshness) return Future.value(Right(_gate));
    }
    return _inFlight ??= _fetch().whenComplete(() => _inFlight = null);
  }

  Future<Either<Failure, AppVersionGate?>> _fetch() async {
    final result = await _config.versionGate();
    result.fold((_) {}, (gate) {
      _gate = gate;
      _fetchedAt = clock.now();
    });
    return result;
  }

  Future<AppUpdate> _decide(AppVersionGate? gate) async {
    if (gate == null) return const AppUpdate.none();
    switch (gate.kind) {
      case AppUpdateKind.none:
        return const AppUpdate.none();
      case AppUpdateKind.mandatory:
        return AppUpdate.mandatory(storeUrl: gate.storeUrl);
      case AppUpdateKind.optional:
        String? dismissed;
        try {
          dismissed = await _dismissal.read();
        } on Object {
          // An unreadable dismissal shows the banner again.
        }
        if (dismissed == gate.latestVersion) return const AppUpdate.none();
        return AppUpdate.optional(
          latestVersion: gate.latestVersion,
          storeUrl: gate.storeUrl,
        );
    }
  }

  Either<Failure, AppUpdate> _failed(Failure failure) {
    unawaited(Analytics.track(LoadAppUpdateUseCaseEvent.failure(failure)));
    return Left(failure);
  }
}
