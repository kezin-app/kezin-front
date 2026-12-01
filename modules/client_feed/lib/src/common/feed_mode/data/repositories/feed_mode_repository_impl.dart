import 'package:client_feed/src/common/feed_mode/data/datasources/feed_mode_remote_data_source.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_cache_key.dart';
import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';
import 'package:client_feed/src/common/feed_mode/domain/repositories/feed_mode_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: FeedModeRepository)
class FeedModeRepositoryImpl implements FeedModeRepository {
  FeedModeRepositoryImpl(this._remoteDataSource, this._storage);

  /// The guest's mode on the device (BRQ-03 R7).
  static const guestModeKey = 'guest_feed_mode';

  final FeedModeRemoteDataSource _remoteDataSource;
  final LocalStorage _storage;

  @override
  FutureEither<FeedMode> readUserMode() async {
    try {
      return Right(FeedMode.fromWire(await _remoteDataSource.readFeedMode()));
    } on Object catch (error) {
      return Left(await _failure(error, 'readUserMode'));
    }
  }

  @override
  FutureEither<Unit> writeUserMode(FeedMode mode) async {
    try {
      await _remoteDataSource.writeFeedMode(mode.wireValue);
      // The order changed: the cached page of the user is out of date.
      await _dropCachedUserFeed();
      return const Right(unit);
    } on Object catch (error) {
      return Left(await _failure(error, 'writeUserMode'));
    }
  }

  @override
  Future<FeedMode> readGuestMode() async {
    try {
      return FeedMode.fromWire(await _storage.read(key: guestModeKey));
    } on Object {
      // An unreadable value reads as the default.
      return FeedMode.personalized;
    }
  }

  @override
  FutureEither<Unit> writeGuestMode(FeedMode mode) async {
    try {
      await _storage.write(key: guestModeKey, value: mode.wireValue);
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.writeGuestMode'));
    }
  }

  Future<void> _dropCachedUserFeed() async {
    try {
      await _storage.delete(key: feedFirstPageCacheKey());
    } on Object {
      // The cache is best effort.
    }
  }

  Future<Failure> _failure(Object error, String operation) async {
    if (error is Exception) {
      return error.toFailure(source: '$runtimeType.$operation');
    }
    // A response that does not match the contract (generated decoders throw
    // errors, not exceptions).
    return InvalidResponseFailure(source: '$runtimeType.$operation');
  }
}
