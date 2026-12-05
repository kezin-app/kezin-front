import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/common/data/mappers/auth_staff_identity_mapper.dart';
import 'package:admin_auth/src/common/data/stores/staff_session_store.dart';
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:admin_auth/src/features/sign_in/data/datasources/sign_in_remote_data_source.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:admin_auth/src/features/sign_in/domain/repositories/sign_in_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SignInRepository)
class SignInRepositoryImpl implements SignInRepository {
  SignInRepositoryImpl(this._remoteDataSource, this._sessionStore);

  final SignInRemoteDataSource _remoteDataSource;
  final StaffSessionStore _sessionStore;

  @override
  Either<Failure, StaffSessionEndReason?> get sessionEndReason =>
      Right(_sessionStore.endReason);

  @override
  FutureEither<StaffMember> signIn({
    required String email,
    required String password,
  }) async {
    final source = '$runtimeType.signIn';
    try {
      final session = await _remoteDataSource.signIn(
        AuthStaffSignInRequest(email: email, password: password),
      );
      final staff = session.staff.toEntity();
      _sessionStore.open(accessToken: session.accessToken, staff: staff);
      return Right(staff);
    } on Object catch (error) {
      return Left(_signInFailure(error.toAdminApiFailure(source: source)));
    }
  }

  static Failure _signInFailure(Failure failure) {
    if (failure is! AdminApiFailure) return failure;
    final source = failure.source;
    final details = failure.details;
    return switch (failure.errorCode) {
      'STAFF_CREDENTIALS_INVALID' => StaffCredentialsInvalidFailure(
        source: source,
        details: details,
      ),
      'STAFF_ACCOUNT_LOCKED' => StaffAccountLockedFailure(
        source: source,
        blockedUntil: failure.blockedUntil,
        details: details,
      ),
      'STAFF_ACCOUNT_DISABLED' => StaffAccountDisabledFailure(
        source: source,
        details: details,
      ),
      'ACCOUNT_SUSPENDED' => StaffAccountSuspendedFailure(
        source: source,
        details: details,
      ),
      'RATE_LIMITED' => StaffSignInRateLimitedFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
