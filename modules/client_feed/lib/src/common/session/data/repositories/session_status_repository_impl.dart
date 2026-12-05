import 'package:client_feed/src/common/session/domain/repositories/session_status_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads the session from the [TokenStorage]: a stored refresh token is a
/// signed-in user.
@LazySingleton(as: SessionStatusRepository)
class SessionStatusRepositoryImpl implements SessionStatusRepository {
  SessionStatusRepositoryImpl(this._tokenStorage);

  final TokenStorage _tokenStorage;

  @override
  FutureEither<bool> isSignedIn() async {
    try {
      return Right(await _tokenStorage.containsRefreshToken());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.isSignedIn'));
    }
  }
}
