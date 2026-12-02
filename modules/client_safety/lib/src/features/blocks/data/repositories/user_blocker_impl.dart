import 'package:client_safety/src/common/blocking/domain/repositories/user_blocker.dart';
import 'package:client_safety/src/features/blocks/domain/repositories/blocks_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: UserBlocker)
class UserBlockerImpl implements UserBlocker {
  UserBlockerImpl(this._repository);

  final BlocksRepository _repository;

  @override
  FutureEither<Unit> block(String userId) async =>
      (await _repository.create(userId)).map((_) => unit);
}
