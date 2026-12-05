import 'dart:convert';

import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_type.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The last list on the device's [LocalStorage], one key per user id. An
/// unreadable value reads as no list.
@Singleton(as: NotificationCache)
class LocalNotificationCache implements NotificationCache {
  LocalNotificationCache(this._storage);

  static const keyPrefix = 'notification_center_';

  final LocalStorage _storage;

  @override
  Future<List<AppNotification>?> read(String userId) async {
    try {
      final raw = await _storage.read(key: '$keyPrefix$userId');
      if (raw == null) return null;
      final list = jsonDecode(raw);
      if (list is! List) return null;
      return [
        for (final entry in list)
          if (entry is Map<String, Object?>) _decode(entry),
      ];
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String userId, List<AppNotification> items) async {
    try {
      await _storage.write(
        key: '$keyPrefix$userId',
        value: jsonEncode(items.map(_encode).toList()),
      );
    } on Object {
      // A cache that cannot be written only costs the offline copy.
    }
  }

  @override
  Future<void> clear(String userId) =>
      _storage.delete(key: '$keyPrefix$userId');

  Map<String, Object?> _encode(AppNotification n) => {
    'id': n.id,
    'type': n.type.name,
    'title': n.title,
    'message': n.message,
    'event_title': n.eventTitle,
    'created_at': n.createdAt.toIso8601String(),
    'is_read': n.isRead,
    'target_type': n.target.type.name,
    'event_id': n.target.eventId,
    'chat_id': n.target.chatId,
    'request_id': n.target.requestId,
    'decision_id': n.target.decisionId,
  };

  AppNotification _decode(Map<String, Object?> json) => AppNotification(
    id: json['id'] as String? ?? '',
    type:
        NotificationType.values.asNameMap()[json['type']] ??
        NotificationType.unknown,
    title: json['title'] as String? ?? '',
    message: json['message'] as String? ?? '',
    eventTitle: json['event_title'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String? ?? ''),
    isRead: json['is_read'] as bool? ?? false,
    target: NotificationTarget(
      type:
          NotificationTargetType.values.asNameMap()[json['target_type']] ??
          NotificationTargetType.none,
      eventId: json['event_id'] as String?,
      chatId: json['chat_id'] as String?,
      requestId: json['request_id'] as String?,
      decisionId: json['decision_id'] as String?,
    ),
  );
}
