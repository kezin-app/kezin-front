import 'dart:async';
import 'dart:math';

import 'package:app_settings/app_settings.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:core/core.dart';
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
  Future<PushPermission> permission() async {
    final raw = await _storage.read(key: permissionKey);
    return PushPermission.values.asNameMap()[raw] ?? PushPermission.notAsked;
  }

  @override
  Future<PushPermission> requestPermission() async {
    const answer = PushPermission.granted;
    await _storage.write(key: permissionKey, value: answer.name);
    return answer;
  }

  @override
  Future<String?> token() async {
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
  Future<void> deleteToken() => _storage.delete(key: tokenKey);

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  Stream<PushMessage> get openedMessages => const Stream.empty();

  @override
  Stream<PushActionTap> get actionTaps => const Stream.empty();

  @override
  Future<PushMessage?> initialMessage() async => null;

  @override
  Future<void> openSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);
}
