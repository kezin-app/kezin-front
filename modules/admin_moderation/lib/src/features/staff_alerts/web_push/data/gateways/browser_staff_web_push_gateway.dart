import 'package:admin_moderation/src/features/staff_alerts/web_push/data/gateways/browser_push_bridge.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_permission.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/gateways/staff_web_push_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Web push of the staff member's browser (BRQ-13 A2), through the page's
/// `staff_push.js` and the Firebase web SDK. Off the web the bridge says
/// "unsupported", so every call is a no-op. A browser error is a failure.
@LazySingleton(as: StaffWebPushGateway)
class BrowserStaffWebPushGateway implements StaffWebPushGateway {
  BrowserStaffWebPushGateway() : this.withBridge(createBrowserPushBridge());

  @visibleForTesting
  BrowserStaffWebPushGateway.withBridge(this._bridge);

  final BrowserPushBridge _bridge;

  @override
  FutureEither<WebPushPermission> permission() =>
      _guard('permission', () async => _permission(_bridge.permission()));

  @override
  FutureEither<WebPushPermission> requestPermission() => _guard(
    'requestPermission',
    () async => _permission(await _bridge.requestPermission()),
  );

  @override
  FutureEither<String?> token() => _guard('token', _bridge.token);

  @override
  FutureEither<Unit> deleteToken() => _guard('deleteToken', () async {
    await _bridge.deleteToken();
    return unit;
  });

  @override
  FutureEither<bool> wasPromptShown() =>
      _guard('wasPromptShown', () async => _bridge.promptShown);

  @override
  FutureEither<Unit> markPromptShown() => _guard('markPromptShown', () async {
    _bridge.markPromptShown();
    return unit;
  });

  FutureEither<T> _guard<T>(
    String operation,
    Future<T> Function() body,
  ) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }

  static WebPushPermission _permission(String name) => switch (name) {
    'granted' => WebPushPermission.granted,
    'denied' => WebPushPermission.denied,
    'not_asked' => WebPushPermission.notAsked,
    _ => WebPushPermission.unsupported,
  };
}
