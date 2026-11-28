import 'package:client_auth/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:client_auth/src/features/pending_intent/domain/failures/pending_intent_storage_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Takes the pending intent after sign-in or registration and decides what
/// happens (BRQ-01 S2, A5, AC4; Story 101.7, D4): a destination opens, an
/// action with a registered handler is offered behind a prompt, anything
/// else (nothing, expired, unreadable, no handler) is dropped. The intent
/// is removed when taken, so it is resolved once; cancelling the prompt
/// needs nothing more.
@lazySingleton
class ResolvePendingIntentUseCase
    extends UseCase<PendingResolution, PendingActionRegistry> {
  ResolvePendingIntentUseCase(this._store);

  final PendingIntentStore _store;

  /// [params] holds the handlers the app registered.
  @override
  FutureEither<PendingResolution> call(PendingActionRegistry params) async {
    final PendingIntent? intent;
    try {
      intent = await _store.take();
    } on Object {
      return Left(PendingIntentStorageFailure(source: '$runtimeType'));
    }
    return Right(switch (intent) {
      PendingDestination() => OpenPendingDestination(intent),
      PendingAction() when params.hasHandler(intent.type) =>
        ConfirmPendingAction(intent),
      _ => const NoPendingResolution(),
    });
  }
}
