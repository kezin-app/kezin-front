import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:client_notifications/src/common/domain/entities/notification_type.dart';

/// The settings label of a service notification type (BRQ-10 R1).
String notificationTypeLabel(
  ClientNotificationsLocalizations l10n,
  NotificationType type,
) => switch (type) {
  NotificationType.joinRequestReceived => l10n.notificationTypeJoinRequests,
  NotificationType.joinRequestDecided => l10n.notificationTypeRequestAnswers,
  NotificationType.waitlistPromoted => l10n.notificationTypeWaitlist,
  NotificationType.eventChanged => l10n.notificationTypeEventChanged,
  NotificationType.eventCancelled => l10n.notificationTypeEventCancelled,
  NotificationType.reminder24h => l10n.notificationTypeReminder24h,
  NotificationType.reminder2h => l10n.notificationTypeReminder2h,
  NotificationType.eventReviewStatus => l10n.notificationTypeEventReview,
  NotificationType.chatMessage => l10n.notificationTypeChat,
  NotificationType.caseUpdate => l10n.notificationTypeCases,
  NotificationType.decisionApplied => l10n.notificationTypeDecisions,
  NotificationType.eventInvitation => l10n.notificationTypeInvitations,
  NotificationType.accountSecurity => l10n.notificationTypeAccount,
  NotificationType.dataExport => l10n.notificationTypeDataExport,
  NotificationType.checkOffReminder => l10n.notificationTypeCheckOff,
  NotificationType.marketingRecommendation ||
  NotificationType.marketingNews ||
  NotificationType.incidentNotice ||
  NotificationType.unknown => l10n.notificationTypeOther,
};
