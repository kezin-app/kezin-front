import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:core/core.dart';
import 'package:shared/admin_navigation.dart';

/// What the server's stable error codes of the users module say to staff
/// (never the server's message text).
extension AdminUsersFailureX on Failure {
  String? get usersErrorCode {
    final failure = this;
    return failure is AdminApiFailure ? failure.errorCode : null;
  }

  /// The request cannot succeed by repeating it: the user, the request or
  /// the account it points to is gone or in another state.
  bool get isUsersStale => switch (usersErrorCode) {
    'ADMIN_DSR_NOT_FOUND' ||
    'ADMIN_DSR_INVALID_STATE' ||
    'ADMIN_LEGAL_HOLD_NOT_FOUND' ||
    'ADMIN_LEGAL_HOLD_ALREADY_RELEASED' ||
    'ADMIN_STAFF_NOT_FOUND' => true,
    _ => false,
  };

  /// The text for this failure; a code without its own text falls back to
  /// the generic one.
  String usersMessage(AdminUsersLocalizations l10n) {
    if (isForbidden) return l10n.failForbidden;
    if (this is NoConnectionFailure) return l10n.failOffline;
    return switch (usersErrorCode) {
      'VALIDATION_ERROR' => l10n.failValidation,
      'USER_NOT_FOUND' => l10n.failUserNotFound,
      'ADMIN_DSR_PHONE_MISSING' => l10n.failDsrPhoneMissing,
      'ADMIN_DSR_ALREADY_OPEN' => l10n.failDsrAlreadyOpen,
      'OTP_DELIVERY_FAILED' => l10n.failOtpDeliveryFailed,
      'OTP_CODE_INVALID' => l10n.failOtpCodeInvalid,
      'ADMIN_DSR_VERIFICATION_EXPIRED' => l10n.failDsrVerificationExpired,
      'ADMIN_DSR_INVALID_STATE' => l10n.failDsrInvalidState,
      'ADMIN_DSR_NOT_FOUND' => l10n.failDsrNotFound,
      'ADMIN_DSR_NOT_VERIFIED' => l10n.failDsrNotVerified,
      'DELETION_ALREADY_REQUESTED' => l10n.failDeletionAlreadyRequested,
      'ADMIN_STAFF_EMAIL_TAKEN' => l10n.failStaffEmailTaken,
      'ADMIN_STAFF_EMERGENCY_ROLE_INVALID' => l10n.failStaffEmergencyRole,
      'ADMIN_STAFF_SELF_CHANGE_FORBIDDEN' => l10n.failStaffSelfChange,
      'ADMIN_STAFF_LAST_SUPER_ADMIN' => l10n.failStaffLastSuperAdmin,
      'ADMIN_STAFF_NOT_FOUND' => l10n.failStaffNotFound,
      'ADMIN_LEGAL_HOLD_NOT_FOUND' => l10n.failLegalHoldNotFound,
      'ADMIN_LEGAL_HOLD_ALREADY_RELEASED' => l10n.failLegalHoldAlreadyReleased,
      _ => l10n.failGeneric,
    };
  }
}
