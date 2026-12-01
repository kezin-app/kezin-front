import 'dart:async';

import 'package:client_feed/src/features/onboarding/domain/analytics/onboarding_events.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Finishes the guest onboarding (BRQ-01 S1 steps 1–2, R2, A1): the choices
/// [GuestChoices] are stored only on the device, no server-side guest profile
/// is created; null means "Skip" and stores nothing, which gives the Almaty
/// feed ordered by start time. Either way the onboarding is not shown again.
@lazySingleton
class FinishOnboardingUseCase extends UseCase<Unit, GuestChoices?> {
  FinishOnboardingUseCase(this._store);

  final GuestChoicesStore _store;

  @override
  FutureEither<Unit> call(GuestChoices? params) async {
    try {
      await _store.finish(params == null || params.isEmpty ? null : params);
      return const Right(unit);
    } on Object {
      final failure = UnknownFailure(source: '$runtimeType');
      unawaited(
        Analytics.track(OnboardingUseCaseEvent.failure('finish', failure)),
      );
      return Left(failure);
    }
  }
}
