import 'dart:math';

import 'package:core/api/client/api_request_headers_provider.dart';
import 'package:core/shared/services/device_info_service.dart';
import 'package:core/storage/secure/secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// The client headers of the `/v1` contract, sent on every request:
/// `X-Client-Instance`, `X-Client-Platform` and `X-App-Version`.
///
/// The instance value is random, created once per install and kept in
/// secure storage; it is only a rate-limit key (BRQ-01 R3, R8) and carries
/// no device or hardware identifier. Register it with
/// `ApiClientFactory.registerHeadersProvider`.
@lazySingleton
class ClientHeadersProvider implements ApiRequestHeadersProvider {
  ClientHeadersProvider(this._secureStorage, this._deviceInfoService);

  static const instanceHeader = 'X-Client-Instance';
  static const platformHeader = 'X-Client-Platform';
  static const appVersionHeader = 'X-App-Version';

  /// Secure-storage key of the install's instance value.
  static const instanceStorageKey = 'client_instance';

  /// Length of the instance value (the contract allows 16–64).
  static const instanceLength = 32;

  static const _alphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  final SecureStorage _secureStorage;
  final DeviceInfoService _deviceInfoService;

  Future<Map<String, String>>? _headers;

  @override
  Future<Map<String, dynamic>> headers() async {
    final pending = _headers ??= _load();
    try {
      return await pending;
    } on Object {
      // Try again on the next request.
      if (identical(_headers, pending)) _headers = null;
      rethrow;
    }
  }

  Future<Map<String, String>> _load() async {
    final instance = await _instance();
    final appInfo = await _deviceInfoService.getAppInfo();
    final platform = clientPlatform;
    return {
      instanceHeader: instance,
      platformHeader: ?platform,
      appVersionHeader: appInfo.version,
    };
  }

  Future<String> _instance() async {
    final stored = await _secureStorage.read(key: instanceStorageKey);
    if (stored != null && stored.length == instanceLength) return stored;
    final random = Random.secure();
    final created = String.fromCharCodes(
      List.generate(
        instanceLength,
        (_) => _alphabet.codeUnitAt(random.nextInt(_alphabet.length)),
      ),
    );
    await _secureStorage.write(key: instanceStorageKey, value: created);
    return created;
  }

  /// The contract `ClientPlatform` of this build: `ios`, `android` or
  /// `web`; null on other platforms (desktop development builds).
  static String? get clientPlatform {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'ios',
      TargetPlatform.android => 'android',
      _ => null,
    };
  }
}
