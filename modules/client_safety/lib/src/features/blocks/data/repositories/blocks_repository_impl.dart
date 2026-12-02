import 'package:client_safety/src/features/blocks/data/datasources/blocks_remote_data_source.dart';
import 'package:client_safety/src/features/blocks/domain/entities/blocked_user.dart';
import 'package:client_safety/src/features/blocks/domain/repositories/blocks_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: BlocksRepository)
class BlocksRepositoryImpl implements BlocksRepository {
  BlocksRepositoryImpl(this._remote);

  final BlocksRemoteDataSource _remote;

  @override
  FutureEither<List<BlockedUser>> list() => _run('list', () async {
    final page = await _remote.list();
    return [
      for (final entry in page.items)
        BlockedUser(
          userId: entry.blockedUser.userId,
          name: entry.blockedUser.displayName,
          avatarUrl: entry.blockedUser.avatar?.url,
          blockedAt: entry.createdAt,
        ),
    ]..sort((a, b) => b.blockedAt.compareTo(a.blockedAt));
  });

  @override
  FutureEither<BlockedUser> create(String userId) => _run('create', () async {
    final response = await _remote.create(userId);
    return BlockedUser(
      userId: response.blockedUser.userId,
      name: response.blockedUser.displayName,
      avatarUrl: response.blockedUser.avatar?.url,
      blockedAt: response.createdAt,
    );
  });

  @override
  FutureEither<Unit> delete(String userId) => _run('delete', () async {
    await _remote.delete(userId);
    return unit;
  });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
