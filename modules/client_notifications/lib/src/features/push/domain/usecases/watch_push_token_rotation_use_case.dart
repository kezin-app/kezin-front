import 'dart:async';

import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/usecases/sync_push_token_use_case.dart';
import 'package:injectable/injectable.dart';

/// Registers the new token each time FCM rotates it, while a user is signed
/// in (contract: "when FCM rotates the token"). Emits whether it was stored.
@lazySingleton
class WatchPushTokenRotationUseCase {
  WatchPushTokenRotationUseCase(this._gateway, this._sync);

  final PushGateway _gateway;
  final SyncPushTokenUseCase _sync;

  Stream<bool> call({required bool Function() signedIn}) => _gateway
      .tokenRefreshes
      .where((_) => signedIn())
      .asyncMap(
        (token) async =>
            (await _sync(SyncPushTokenParams(token: token)))
                .getOrElse(() => false),
      );
}
