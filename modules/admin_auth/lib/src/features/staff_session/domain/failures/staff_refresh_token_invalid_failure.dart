import 'package:core/core.dart';

/// `REFRESH_TOKEN_INVALID`: no valid refresh cookie (for example a first
/// open, or a reload after signing out).
final class StaffRefreshTokenInvalidFailure extends Failure {
  const StaffRefreshTokenInvalidFailure({required super.source, super.details});
}
