import 'package:client_auth/src/features/pending_intent/domain/failures/pending_intent_storage_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Forgets the pending intent: on sign-out and when another account signs
/// in than the one whose session ended (Story 101.7, D6).
@lazySingleton
class ClearPendingIntentUseCase extends UseCase<Unit, NoParams> {
  ClearPendingIntentUseCase(this._store);

  final PendingIntentStore _store;

  @override
  FutureEither<Unit> call(NoParams params) async {
    try {
      await _store.clear();
      return const Right(unit);
    } on Object {
      return Left(PendingIntentStorageFailure(source: '$runtimeType'));
    }
  }
}
