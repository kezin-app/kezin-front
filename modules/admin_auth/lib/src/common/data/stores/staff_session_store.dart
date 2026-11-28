import 'dart:async';

import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/common/domain/entities/staff_member.dart';
import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:injectable/injectable.dart';

/// The open staff session, in memory only: the access token lives in
/// [StaffAccessTokenStore] (sent as `StaffBearer`), the staff member here.
/// A reload starts empty; the startup refresh (cookie) opens it again.
@lazySingleton
class StaffSessionStore {
  StaffSessionStore(this._tokenStore);

  final StaffAccessTokenStore _tokenStore;
  final StreamController<StaffMember?> _changes =
      StreamController<StaffMember?>.broadcast(sync: true);
  final Set<String> _sessionTokens = <String>{};
  StaffMember? _staff;
  StaffSessionEndReason? _endReason;

  StaffMember? get staff => _staff;

  /// Why the server ended the last session, until a session opens again or
  /// the staff member signs out (shown on the sign-in screen).
  StaffSessionEndReason? get endReason => _endReason;

  /// The access token held for the open session, if any.
  String? get accessToken => _tokenStore.token;

  /// Emits [staff] after every change.
  Stream<StaffMember?> get changes => _changes.stream;

  /// Whether [token] was issued to the open session (any of its renewals),
  /// not to an earlier or a later one.
  bool ownsToken(String? token) =>
      token != null && _sessionTokens.contains(token);

  void open({required String accessToken, required StaffMember staff}) {
    _tokenStore.save(accessToken);
    _sessionTokens.add(accessToken);
    _endReason = null;
    updateStaff(staff);
  }

  /// Replaces the staff member of the open session (from `auth/me`).
  void updateStaff(StaffMember staff) {
    if (_staff == staff) return;
    _staff = staff;
    _changes.add(staff);
  }

  /// Drops the session; [endReason] tells why the server ended it (null
  /// for a sign-out).
  void clear({StaffSessionEndReason? endReason}) {
    _tokenStore.clear();
    _sessionTokens.clear();
    _endReason = endReason;
    if (_staff == null) return;
    _staff = null;
    _changes.add(null);
  }
}
