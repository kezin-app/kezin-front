import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_permission.dart';

/// What the browser offers for web push. Only a browser implements it
/// (`apps/admin_app`); everywhere else `UnsupportedStaffWebPushGateway`
/// answers "unsupported", so the module compiles and tests off the web.
abstract interface class StaffWebPushGateway {
  /// The current notification permission; never opens a prompt.
  Future<WebPushPermission> permission();

  /// Opens the browser permission prompt and returns the answer. Called only
  /// from a staff member's click on "Allow notifications".
  Future<WebPushPermission> requestPermission();

  /// This browser's FCM web-push token, or null when none could be made.
  Future<String?> token();

  /// Drops this browser's FCM token.
  Future<void> deleteToken();

  /// Whether the explanation was already shown in this browser.
  Future<bool> wasPromptShown();

  Future<void> markPromptShown();
}
