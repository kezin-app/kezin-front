import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:injectable/injectable.dart';

/// The open staff session, in memory only: the access token lives in
/// [StaffAccessTokenStore] (sent as `StaffBearer`), the staff member here.
/// A reload starts empty (no startup refresh until story 201.4).
@lazySingleton
class StaffSessionStore {
  StaffSessionStore(this._tokenStore);

  final StaffAccessTokenStore _tokenStore;
  StaffMember? _staff;

  StaffMember? get staff => _staff;

  void open({required String accessToken, required StaffMember staff}) {
    _tokenStore.save(accessToken);
    _staff = staff;
  }

  void clear() {
    _tokenStore.clear();
    _staff = null;
  }
}
