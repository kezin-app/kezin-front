import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/gateways/browser_push_bridge.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/data/gateways/browser_staff_web_push_gateway.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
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
      expect(
        (await gateway.permission()).value,
        entry.value,
        reason: entry.key,
      );
    }
  });

  test('the prompt answer, token and cleanup go through the bridge', () async {
    final bridge = _Bridge(afterRequest: 'denied');
    final gateway = BrowserStaffWebPushGateway.withBridge(bridge);
    expect((await gateway.wasPromptShown()).value, isFalse);
    await gateway.markPromptShown();
    expect((await gateway.wasPromptShown()).value, isTrue);
    expect((await gateway.requestPermission()).value, WebPushPermission.denied);
    expect((await gateway.token()).value, 'fcm-token');
    await gateway.deleteToken();
    expect(bridge.deleted, isTrue);
  });

  test('off the web there is no push', () async {
    final gateway = BrowserStaffWebPushGateway();
    expect((await gateway.permission()).value, WebPushPermission.unsupported);
    expect((await gateway.token()).value, isNull);
  });
}

extension _EitherValue<T> on Either<Failure, T> {
  T get value => getOrElse(() => throw StateError('$this'));
}
