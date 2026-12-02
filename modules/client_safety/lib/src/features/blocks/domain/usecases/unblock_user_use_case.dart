import 'dart:async';

import 'package:client_safety/src/features/blocks/domain/analytics/blocks_events.dart';
import 'package:client_safety/src/features/blocks/domain/repositories/blocks_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Unblocks a person; they are not told (BRQ-11 S3).
@lazySingleton
class UnblockUserUseCase extends UseCase<Unit, String> {
  UnblockUserUseCase(this._repository);

  final BlocksRepository _repository;

  @override
  FutureEither<Unit> call(String params) async {
    try {
      final result = await _repository.delete(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(BlocksUseCaseEvent.failure('unblock', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
