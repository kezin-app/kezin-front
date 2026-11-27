import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:core/core.dart';

abstract class SignInRepository {
  /// Signs in with e-mail and password and opens the staff session in
  /// memory. Fails with a `SignInFailure` for the sign-in error codes.
  FutureEither<StaffMember> signIn({
    required String email,
    required String password,
  });
}
