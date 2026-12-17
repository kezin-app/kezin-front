import 'dart:js_interop';

import 'package:admin_moderation/src/features/staff_alerts/web_push/data/gateways/browser_push_bridge.dart';

/// `window.staffPush` of `apps/admin_app/web/staff_push.js`.
@JS()
extension type _PushGlobal._(JSObject _) implements JSObject {
  external String permission();

  external JSPromise<JSString> requestPermission();

  external JSPromise<JSString?> token();

  external JSPromise<JSAny?> deleteToken();

  external bool promptShown();

  external void markPromptShown();
}

@JS('staffPush')
external _PushGlobal? get _pushGlobal;

/// The bridge of a browser. A page without `staff_push.js` (a blocked
/// script, an old cache) reports "unsupported".
BrowserPushBridge createBrowserPushBridge() => _WebBridge();

class _WebBridge implements BrowserPushBridge {
  _PushGlobal? get _push => _pushGlobal;

  @override
  String permission() => _push?.permission() ?? 'unsupported';

  @override
  Future<String> requestPermission() async {
    final push = _push;
    if (push == null) return 'unsupported';
    return (await push.requestPermission().toDart).toDart;
  }

  @override
  Future<String?> token() async {
    final push = _push;
    if (push == null) return null;
    return (await push.token().toDart)?.toDart;
  }

  @override
  Future<void> deleteToken() async {
    final push = _push;
    if (push != null) await push.deleteToken().toDart;
  }

  @override
  bool get promptShown => _push?.promptShown() ?? true;

  @override
  void markPromptShown() => _push?.markPromptShown();
}
