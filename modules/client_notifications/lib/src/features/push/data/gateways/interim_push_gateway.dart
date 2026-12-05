import 'dart:async';
import 'dart:math';

import 'package:app_settings/app_settings.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Stands in for FCM until the Firebase apps and the APNs key exist
/// (config-todos M6; Story 110.2 D1). It keeps the flow testable end to end
/// on a device: the permission answer is remembered on the device as if the
/// OS dialog had been granted, the token is a fake value made once per
/// install, and no push ever arrives. Replace it with an FCM adapter
/// (`firebase_messaging`, Swift Package Manager on iOS) that implements
/// [PushGateway].
@Singleton(as: PushGateway)
class InterimPushGateway implements PushGateway {
  InterimPushGateway(this._storage);

  static const permissionKey = 'push_interim_permission';
  static const tokenKey = 'push_interim_token';

  final LocalStorage _storage;

  @override
  FutureEither<PushPermission> permission() => _guard('permission', () async {
    final raw = await _storage.read(key: permissionKey);
    return PushPermission.values.asNameMap()[raw] ?? PushPermission.notAsked;
  });

  @override
  FutureEither<PushPermission> requestPermission() =>
      _guard('requestPermission', () async {
        const answer = PushPermission.granted;
        await _storage.write(key: permissionKey, value: answer.name);
        return answer;
      });

  @override
  FutureEither<String?> token() => _guard('token', _token);

  Future<String?> _token() async {
    final kept = await _storage.read(key: tokenKey);
    if (kept != null) return kept;
    final random = Random.secure();
    final suffix = List.generate(
      24,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    final token = 'interim-push-token-$suffix';
    await _storage.write(key: tokenKey, value: token);
    return token;
  }

  @override
  FutureEither<Unit> deleteToken() => _guard('deleteToken', () async {
    await _storage.delete(key: tokenKey);
    return unit;
  });

  @override
  StreamEither<String> get tokenRefreshes => const Stream.empty();

  @override
  StreamEither<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  StreamEither<PushMessage> get openedMessages => const Stream.empty();

  @override
  StreamEither<PushActionTap> get actionTaps => const Stream.empty();

  @override
  FutureEither<PushMessage?> initialMessage() async => const Right(null);

  @override
  FutureEither<Unit> openSettings() => _guard('openSettings', () async {
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
    return unit;
  });

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
