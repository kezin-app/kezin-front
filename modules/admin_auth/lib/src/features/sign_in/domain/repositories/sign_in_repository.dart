import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

abstract class SignInRepository {
  /// Signs in with e-mail and password and opens the staff session in
  /// memory. Fails with a `SignInFailure` for the sign-in error codes.
  FutureEither<StaffMember> signIn({
    required String email,
    required String password,
  });

  /// Why the server ended the last session, if it did (shown above the
  /// form until someone signs in).
  Either<Failure, StaffSessionEndReason?> get sessionEndReason;
}
