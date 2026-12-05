import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/repositories/push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SyncPushTokenParams extends Equatable {
  const SyncPushTokenParams({this.token});

  /// A token FCM just rotated to; null reads the current one.
  final String? token;

  @override
  List<Object?> get props => [token];
}

/// Registers this device's token with the current OS permission
/// (`notifications_register_push_token`, BRQ-10 S1 step 3, A1): at sign-in,
/// at every launch, after the permission answer and when FCM rotates the
/// token. A device whose user was never asked is not registered yet. Returns
/// whether the token was stored.
@lazySingleton
class SyncPushTokenUseCase extends UseCase<bool, SyncPushTokenParams> {
  SyncPushTokenUseCase(this._gateway, this._tokens);

  final PushGateway _gateway;
  final PushTokenRepository _tokens;

  @override
  FutureEither<bool> call(SyncPushTokenParams params) async {
    try {
      final permission = await _gateway.permission();
      if (permission == PushPermission.notAsked) return const Right(false);
      final token = params.token ?? await _gateway.token();
      if (token == null || token.isEmpty) return const Right(false);
      final result = await _tokens.register(
        token: token,
        permission: permission,
      );
      return result.map((_) => true);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.call'));
    }
  }
}
