import 'package:client_notifications/src/features/push/domain/entities/push_action_tap.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_message.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';

/// What the device offers for push (APNs / FCM). The app uses an interim
/// adapter until the FCM plugin and the Firebase apps are configured
/// (config-todos M6; Story 110.2 D1).
abstract interface class PushGateway {
  /// The current OS permission; never opens a prompt.
  Future<PushPermission> permission();

  /// Opens the OS permission dialog and returns the answer.
  Future<PushPermission> requestPermission();

  /// This device's FCM registration token, or null when none can be made.
  Future<String?> token();

  /// Drops this device's token at sign-out.
  Future<void> deleteToken();

  /// A new token after FCM rotated it.
  Stream<String> get tokenRefreshes;

  /// Pushes received while the app is in the foreground (no system banner).
  Stream<PushMessage> get foregroundMessages;

  /// Pushes the user tapped while the app was running or in the background.
  Stream<PushMessage> get openedMessages;

  /// Inline actions tapped on a push (N6 "I'm coming"), delivered to the
  /// app without opening a screen.
  Stream<PushActionTap> get actionTaps;

  /// The push whose tap started the app, once; null otherwise.
  Future<PushMessage?> initialMessage();

  /// Opens the OS notification settings of the app.
  Future<void> openSettings();
}
