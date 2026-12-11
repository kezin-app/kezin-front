export 'browser_push_bridge_stub.dart'
    if (dart.library.js_interop) 'browser_push_bridge_web.dart';

/// What the page's `kezin_push.js` offers (BRQ-13 A2): the browser
/// notification permission and this browser's FCM token, behind a
/// platform-neutral interface so the module compiles and tests off the web.
/// Permission names are `unsupported`, `not_asked`, `granted` and `denied`.
abstract interface class BrowserPushBridge {
  String permission();

  Future<String> requestPermission();

  Future<String?> token();

  Future<void> deleteToken();

  bool get promptShown;

  void markPromptShown();
}
