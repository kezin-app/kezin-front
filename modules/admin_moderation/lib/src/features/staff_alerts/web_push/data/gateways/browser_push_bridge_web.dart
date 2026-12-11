import 'dart:js_interop';

import 'package:admin_moderation/src/features/staff_alerts/web_push/data/gateways/browser_push_bridge.dart';

/// `window.kezinPush` of `apps/admin_app/web/kezin_push.js`.
@JS()
extension type _KezinPush._(JSObject _) implements JSObject {
  external String permission();

  external JSPromise<JSString> requestPermission();

  external JSPromise<JSString?> token();

  external JSPromise<JSAny?> deleteToken();

  external bool promptShown();

  external void markPromptShown();
}

@JS('kezinPush')
external _KezinPush? get _kezinPush;

/// The bridge of a browser. A page without `kezin_push.js` (a blocked
/// script, an old cache) reports "unsupported".
BrowserPushBridge createBrowserPushBridge() => _WebBridge();

class _WebBridge implements BrowserPushBridge {
  _KezinPush? get _push => _kezinPush;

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
