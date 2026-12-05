import 'dart:async';

import 'package:client_safety/src/features/blocks/domain/analytics/blocks_events.dart';
import 'package:client_safety/src/features/blocks/domain/entities/blocked_user.dart';
import 'package:client_safety/src/features/blocks/domain/repositories/blocks_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The people the user blocked (BRQ-11 S3 step 2).
@lazySingleton
class ListBlockedUsersUseCase extends UseCase<List<BlockedUser>, NoParams> {
  ListBlockedUsersUseCase(this._repository);

  final BlocksRepository _repository;

  @override
  FutureEither<List<BlockedUser>> call(NoParams params) async {
    try {
      final result = await _repository.list();
      result.fold(
        (failure) => unawaited(
          Analytics.track(BlocksUseCaseEvent.failure('list', failure)),
        ),
        (_) {},
      );
      return result;
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType'));
    }
  }
}
