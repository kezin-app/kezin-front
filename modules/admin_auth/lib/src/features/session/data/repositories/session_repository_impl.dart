import 'package:admin_auth/src/features/session/data/datasources/session_remote_data_source.dart';
import 'package:admin_auth/src/features/session/domain/repositories/session_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: SessionRepository)
class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final SessionRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<bool> hasSession() => _tokenStorage.containsRefreshToken();

  @override
  FutureEither<User> getCurrentUser({ApiCancelToken? cancelToken}) async {
    try {
      return Right(
        await _remoteDataSource.getCurrentUser(cancelToken: cancelToken),
      );
    } on Exception catch (e) {
      if (e is ApiException && e.type == ApiExceptionType.cancel) {
        return Left(Failure.requestCancelled('$runtimeType.getCurrentUser'));
      }
      return Left(await e.toFailure(source: '$runtimeType.getCurrentUser'));
    }
  }

  @override
  FutureEither<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.signOut'));
    } finally {
      await _tokenStorage.clearTokens();
    }
  }

  @override
  Future<void> clearSession() => _tokenStorage.clearTokens();
}
