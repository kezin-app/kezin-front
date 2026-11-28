import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/features/sign_in/domain/analytics/sign_in_events.dart';
import 'package:admin_auth/src/features/sign_in/domain/failures/sign_in_failure.dart';
import 'package:admin_auth/src/features/sign_in/domain/repositories/sign_in_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

class SignInParams {
  const SignInParams({required this.email, required this.password});

  final String email;
  final String password;
}

/// Signs in with e-mail (trimmed) and password. Analytics carry neither.
@lazySingleton
class SignInUseCase extends UseCase<StaffMember, SignInParams> {
  SignInUseCase(this._repository);

  final SignInRepository _repository;

  @override
  FutureEither<StaffMember> call(SignInParams params) async {
    final result = await _repository.signIn(
      email: params.email.trim(),
      password: params.password,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          SignInUseCaseEvent.failure(
            properties: {
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
              AnalyticsPropertyKeys.errorCode: _errorCode(failure),
            },
          ),
        ),
      ),
      (staff) => unawaited(
        Analytics.track(
          SignInUseCaseEvent.success(properties: {'role': staff.role.name}),
        ),
      ),
    );
    return result;
  }
}

String? _errorCode(Failure failure) => switch (failure) {
  StaffCredentialsInvalidFailure() => 'STAFF_CREDENTIALS_INVALID',
  StaffAccountLockedFailure() => 'STAFF_ACCOUNT_LOCKED',
  StaffAccountDisabledFailure() => 'STAFF_ACCOUNT_DISABLED',
  StaffAccountSuspendedFailure() => 'ACCOUNT_SUSPENDED',
  StaffSignInRateLimitedFailure() => 'RATE_LIMITED',
  AdminApiFailure(:final errorCode) => errorCode,
  _ => null,
};
