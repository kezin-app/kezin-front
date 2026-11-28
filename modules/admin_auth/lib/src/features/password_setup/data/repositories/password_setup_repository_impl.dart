import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/features/password_setup/data/datasources/password_setup_remote_data_source.dart';
import 'package:admin_auth/src/features/password_setup/domain/failures/password_setup_failure.dart';
import 'package:admin_auth/src/features/password_setup/domain/repositories/password_setup_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PasswordSetupRepository)
class PasswordSetupRepositoryImpl implements PasswordSetupRepository {
  PasswordSetupRepositoryImpl(this._remoteDataSource);

  final PasswordSetupRemoteDataSource _remoteDataSource;

  @override
  FutureEither<Unit> setUpPassword({
    required String token,
    required String password,
  }) async {
    final source = '$runtimeType.setUpPassword';
    try {
      await _remoteDataSource.setUpPassword(
        AuthStaffPasswordSetupRequest(setupToken: token, password: password),
      );
      return const Right(unit);
    } on Object catch (error) {
      return Left(_setupFailure(error.toAdminApiFailure(source: source)));
    }
  }

  static Failure _setupFailure(Failure failure) {
    if (failure is! AdminApiFailure) return failure;
    final source = failure.source;
    final details = failure.details;
    return switch (failure.errorCode) {
      'SETUP_TOKEN_INVALID' => SetupTokenInvalidFailure(
        source: source,
        details: details,
      ),
      'PASSWORD_TOO_WEAK' => PasswordTooWeakFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
