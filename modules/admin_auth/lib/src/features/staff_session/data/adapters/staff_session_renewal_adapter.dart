import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/features/staff_session/domain/usecases/renew_staff_session_use_case.dart';
import 'package:injectable/injectable.dart';

/// Serves the admin Dio's `401` handling with [RenewStaffSessionUseCase].
@LazySingleton(as: StaffSessionRenewal)
class StaffSessionRenewalAdapter implements StaffSessionRenewal {
  StaffSessionRenewalAdapter(this._renewStaffSession);

  final RenewStaffSessionUseCase _renewStaffSession;

  @override
  Future<bool> renewAfterUnauthorized({
    required String? sentToken,
    required String? errorCode,
  }) async {
    final result = await _renewStaffSession(
      RenewStaffSessionParams(sentToken: sentToken, errorCode: errorCode),
    );
    return result.getOrElse(() => false);
  }
}
