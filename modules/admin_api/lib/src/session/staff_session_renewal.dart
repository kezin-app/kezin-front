/// Renews the staff session after a `401` on a `StaffBearer` call.
///
/// The Web Admin's session owner (`admin_auth`) implements and registers
/// it; `StaffSessionInterceptor` calls it and retries the request once when
/// it answers `true`.
abstract interface class StaffSessionRenewal {
  /// [sentToken] is the access token the failed request carried (null when
  /// it carried none) and [errorCode] the response's `details.error_code`.
  /// Returns `true` when a fresh access token is held and the request should
  /// be sent again; `false` when it should fail as it is (the session may
  /// have ended).
  Future<bool> renewAfterUnauthorized({
    required String? sentToken,
    required String? errorCode,
  });
}
