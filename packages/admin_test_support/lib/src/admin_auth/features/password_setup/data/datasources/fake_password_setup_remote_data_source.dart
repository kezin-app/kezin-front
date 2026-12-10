// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'dart:convert';

import 'package:admin_api/admin_api.dart';
import 'package:admin_auth/src/features/password_setup/data/datasources/password_setup_remote_data_source.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_auth_set_up_password` until the staff auth
/// backend exists. It answers like the contract: a [SuccessResponse], or a
/// `DioException` bad response with an `ErrorResponse` JSON body, so the
/// repository's error mapping runs as it will against the server.
///
/// Tokens [demoTokens] work once each; [expiredToken] and any other token
/// are `SETUP_TOKEN_INVALID` (410). A password from a short common list or
/// with fewer than four distinct characters is `PASSWORD_TOO_WEAK` (422),
/// one over 72 bytes `VALIDATION_FAILED` (422). Setting a password here
/// does not add a sign-in account: the fake sign-in keeps its own seeded
/// accounts.
class FakePasswordSetupRemoteDataSource
    implements PasswordSetupRemoteDataSource {
  FakePasswordSetupRemoteDataSource()
    : this.withDelay(const Duration(milliseconds: 300));

  @visibleForTesting
  FakePasswordSetupRemoteDataSource.withDelay(this.delay);

  final Duration delay;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const setUpPasswordOp = 'password_setup.set_up_password';

  static const demoTokens = [
    'kezin-setup-demo-0000000000000000000001',
    'kezin-setup-demo-0000000000000000000002',
  ];
  static const expiredToken = 'kezin-setup-demo-expired-000000000000000';

  static const _commonPasswords = {
    'password1234',
    '123456789012',
    'qwertyuiopas',
  };
  static const _minDistinctCharacters = 4;
  static const _maxPasswordBytes = 72;
  static const _path = '/v1/admin/auth/password-setup';

  final Set<String> _usedTokens = {};

  @override
  Future<SuccessResponse> setUpPassword(
    AuthStaffPasswordSetupRequest request,
  ) async {
    await FakeCallControl.instance.enter(setUpPasswordOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final token = request.setupToken;
    final password = request.password;

    if (!demoTokens.contains(token) || _usedTokens.contains(token)) {
      throw _error(410, 'SETUP_TOKEN_INVALID');
    }
    if (utf8.encode(password).length > _maxPasswordBytes) {
      throw _error(422, 'VALIDATION_FAILED');
    }
    if (_commonPasswords.contains(password.toLowerCase()) ||
        password.runes.toSet().length < _minDistinctCharacters) {
      throw _error(422, 'PASSWORD_TOO_WEAK');
    }

    _usedTokens.add(token);
    return const SuccessResponse(message: 'Password set.');
  }

  static DioException _error(int statusCode, String errorCode) {
    final request = RequestOptions(path: _path, method: 'POST');
    final body = ErrorResponse(
      message: errorCode,
      code: statusCode,
      details: ErrorDetails(
        type: ErrorPresentation.banner,
        statusCode: statusCode,
        errorCode: errorCode,
      ),
    );
    return DioException.badResponse(
      statusCode: statusCode,
      requestOptions: request,
      response: Response<Object?>(
        requestOptions: request,
        statusCode: statusCode,
        data: body.toJson(),
      ),
    );
  }
}
