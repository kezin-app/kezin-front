import 'package:client_notifications/src/features/notification_center/domain/entities/notification_target.dart';
import 'package:shared/shared.dart';

/// The route contract a target opens (BRQ-10 R1 "Opens", S1 step 4, S3 step
/// 2), or null when the item has nowhere to go.
///
/// - `event` and `event_requests` open the event page (the requests list of
///   the Organizer has no contract yet, Story 110.1 D2);
/// - `chat` opens the chat of the event;
/// - `request` opens the request in My requests;
/// - `decision` opens the moderation decision notice (Story 110.1 D4);
/// - `attendance_check_off` opens "Who was there" (N15);
/// - `notification_settings` opens the notification settings.
ClientRouteContract? resolveNotificationTarget(NotificationTarget target) {
  final eventId = target.eventId;
  final requestId = target.requestId;
  final decisionId = target.decisionId;
  return switch (target.type) {
    NotificationTargetType.event || NotificationTargetType.eventRequests =>
      eventId == null ? null : EventRouteContract(eventId),
    NotificationTargetType.chat =>
      eventId == null ? null : ChatRouteContract(eventId),
    NotificationTargetType.request =>
      requestId == null
          ? const MyRequestsRouteContract()
          : RequestRouteContract(requestId),
    NotificationTargetType.decision =>
      decisionId == null ? null : ModerationDecisionRouteContract(decisionId),
    NotificationTargetType.attendanceCheckOff =>
      eventId == null ? null : AttendanceCheckOffRouteContract(eventId),
    NotificationTargetType.notificationSettings =>
      const NotificationSettingsRouteContract(),
    NotificationTargetType.settings || NotificationTargetType.none => null,
  };
}
