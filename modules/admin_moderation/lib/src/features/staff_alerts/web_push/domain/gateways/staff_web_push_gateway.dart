import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_permission.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What the browser offers for web push. Only a browser implements it
/// (`apps/admin_app`); everywhere else `UnsupportedStaffWebPushGateway`
/// answers "unsupported", so the module compiles and tests off the web.
/// A browser error is a failure; no method throws.
abstract interface class StaffWebPushGateway {
  /// The current notification permission; never opens a prompt.
  FutureEither<WebPushPermission> permission();

  /// Opens the browser permission prompt and returns the answer. Called only
  /// from a staff member's click on "Allow notifications".
  FutureEither<WebPushPermission> requestPermission();

  /// This browser's FCM web-push token, or null when none could be made.
  FutureEither<String?> token();

  /// Drops this browser's FCM token.
  FutureEither<Unit> deleteToken();

  /// Whether the explanation was already shown in this browser.
  FutureEither<bool> wasPromptShown();

  FutureEither<Unit> markPromptShown();
}
