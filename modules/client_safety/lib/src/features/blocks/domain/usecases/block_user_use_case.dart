import 'dart:async';

import 'package:client_safety/src/features/blocks/domain/analytics/blocks_events.dart';
import 'package:client_safety/src/features/blocks/domain/entities/blocked_user.dart';
import 'package:client_safety/src/features/blocks/domain/repositories/blocks_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Blocks a person at once (BRQ-11 S3 step 2); it needs the network and is
/// never queued (A4).
@lazySingleton
class BlockUserUseCase extends UseCase<BlockedUser, String> {
  BlockUserUseCase(this._repository);

  final BlocksRepository _repository;

  @override
  FutureEither<BlockedUser> call(String params) async {
    try {
      final result = await _repository.create(params);
      result.fold(
        (failure) => unawaited(
          Analytics.track(BlocksUseCaseEvent.failure('block', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
