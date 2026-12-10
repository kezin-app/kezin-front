// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/features/staff_session/data/datasources/staff_session_remote_data_source.dart';
import 'package:admin_test_support/src/admin_auth/common/data/fakes/fake_staff_auth_server.dart';
import 'package:flutter/foundation.dart';

/// A test double for the staff session operations until the staff auth
/// backend exists, on the shared [FakeStaffAuthServer] (see there for what
/// it checks). It reads the access token the request would carry from
/// [StaffAccessTokenStore].
class FakeStaffSessionRemoteDataSource implements StaffSessionRemoteDataSource {
  FakeStaffSessionRemoteDataSource(
    FakeStaffAuthServer server,
    StaffAccessTokenStore tokenStore,
  ) : this.withDelay(
        server,
        tokenStore,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeStaffSessionRemoteDataSource.withDelay(
    this._server,
    this._tokenStore, {
    this.delay = Duration.zero,
  });

  final FakeStaffAuthServer _server;
  final StaffAccessTokenStore _tokenStore;
  final Duration delay;

  @override
  Future<AuthStaffSessionResponse> refresh() async {
    await _wait();
    return _server.refresh();
  }

  @override
  Future<AuthStaffMeResponse> currentStaff() async {
    final token = _tokenStore.token;
    await _wait();
    return _server.currentStaff(token);
  }

  @override
  Future<void> signOut() async {
    await _wait();
    _server.signOut();
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
  }
}
