import 'package:admin_app/src/common/data/web_push/browser_push_bridge.dart';

/// The bridge off the web: no browser, no push.
BrowserPushBridge createBrowserPushBridge() => const _UnsupportedBridge();

class _UnsupportedBridge implements BrowserPushBridge {
  const _UnsupportedBridge();

  @override
  String permission() => 'unsupported';

  @override
  Future<String> requestPermission() async => 'unsupported';

  @override
  Future<String?> token() async => null;

  @override
  Future<void> deleteToken() async {}

  @override
  bool get promptShown => true;

  @override
  void markPromptShown() {}
}
