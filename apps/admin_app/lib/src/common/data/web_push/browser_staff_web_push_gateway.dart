import 'package:admin_app/src/common/data/web_push/browser_push_bridge.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Web push of the staff member's browser (BRQ-13 A2), through the page's
/// `kezin_push.js` and the Firebase web SDK. Off the web the bridge says
/// "unsupported", so every call is a no-op.
@LazySingleton(as: StaffWebPushGateway)
class BrowserStaffWebPushGateway implements StaffWebPushGateway {
  BrowserStaffWebPushGateway() : this.withBridge(createBrowserPushBridge());

  @visibleForTesting
  BrowserStaffWebPushGateway.withBridge(this._bridge);

  final BrowserPushBridge _bridge;

  @override
  Future<WebPushPermission> permission() async =>
      _permission(_bridge.permission());

  @override
  Future<WebPushPermission> requestPermission() async =>
      _permission(await _bridge.requestPermission());

  @override
  Future<String?> token() => _bridge.token();

  @override
  Future<void> deleteToken() => _bridge.deleteToken();

  @override
  Future<bool> wasPromptShown() async => _bridge.promptShown;

  @override
  Future<void> markPromptShown() async => _bridge.markPromptShown();

  static WebPushPermission _permission(String name) => switch (name) {
    'granted' => WebPushPermission.granted,
    'denied' => WebPushPermission.denied,
    'not_asked' => WebPushPermission.notAsked,
    _ => WebPushPermission.unsupported,
  };
}
