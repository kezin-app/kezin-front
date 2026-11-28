import 'package:client_auth/src/features/pending_intent/domain/failures/pending_intent_storage_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Stores what a guest was about to do, replacing any earlier intent (BRQ-01
/// R4, S2; Story 101.7, D3).
@lazySingleton
class SavePendingIntentUseCase extends UseCase<Unit, PendingIntent> {
  SavePendingIntentUseCase(this._store);

  final PendingIntentStore _store;

  @override
  FutureEither<Unit> call(PendingIntent params) async {
    try {
      await _store.save(params);
      return const Right(unit);
    } on Object {
      return Left(PendingIntentStorageFailure(source: '$runtimeType'));
    }
  }
}
