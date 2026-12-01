import 'package:admin_app/src/common/data/web_push/browser_push_bridge.dart';
import 'package:admin_app/src/common/data/web_push/browser_staff_web_push_gateway.dart';
import 'package:admin_moderation/admin_moderation.dart';
import 'package:flutter_test/flutter_test.dart';

class _Bridge implements BrowserPushBridge {
  _Bridge({this.current = 'not_asked', this.afterRequest = 'granted'});

  String current;
  String afterRequest;
  bool shown = false;
  bool deleted = false;

  @override
  String permission() => current;

  @override
  Future<String> requestPermission() async => current = afterRequest;

  @override
  Future<String?> token() async => 'fcm-token';

  @override
  Future<void> deleteToken() async => deleted = true;

  @override
  bool get promptShown => shown;

  @override
  void markPromptShown() => shown = true;
}

void main() {
  test('maps the browser permission names', () async {
    final expected = {
      'unsupported': WebPushPermission.unsupported,
      'not_asked': WebPushPermission.notAsked,
      'granted': WebPushPermission.granted,
      'denied': WebPushPermission.denied,
      'something-else': WebPushPermission.unsupported,
    };
    for (final entry in expected.entries) {
      final gateway = BrowserStaffWebPushGateway.withBridge(
        _Bridge(current: entry.key),
      );
      expect(await gateway.permission(), entry.value, reason: entry.key);
    }
  });

  test('the prompt answer, token and cleanup go through the bridge', () async {
    final bridge = _Bridge(afterRequest: 'denied');
    final gateway = BrowserStaffWebPushGateway.withBridge(bridge);
    expect(await gateway.wasPromptShown(), isFalse);
    await gateway.markPromptShown();
    expect(await gateway.wasPromptShown(), isTrue);
    expect(await gateway.requestPermission(), WebPushPermission.denied);
    expect(await gateway.token(), 'fcm-token');
    await gateway.deleteToken();
    expect(bridge.deleted, isTrue);
  });

  test('off the web there is no push', () async {
    final gateway = BrowserStaffWebPushGateway();
    expect(await gateway.permission(), WebPushPermission.unsupported);
    expect(await gateway.token(), isNull);
  });
}
