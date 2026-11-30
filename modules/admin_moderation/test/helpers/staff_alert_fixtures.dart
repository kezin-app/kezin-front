import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';

import 'queue_fixtures.dart';

StaffAlert staffAlert({
  String id = 'alert-1',
  StaffAlertType type = StaffAlertType.caseDeadline80,
  StaffAlertObjectType? objectType = StaffAlertObjectType.caseItem,
  String? objectId = 'case-C-1',
  bool read = false,
  StaffAlertLink? link = StaffAlertLink.caseItem,
  Duration age = const Duration(hours: 1),
}) => StaffAlert(
  alertId: id,
  type: type,
  title: 'Title $id',
  body: 'Body $id',
  objectType: objectType,
  objectId: objectId,
  createdAt: fixtureNow.subtract(age),
  readAt: read ? fixtureNow.subtract(const Duration(minutes: 5)) : null,
  link: link,
);

StaffAlertPage staffAlertPage(
  List<StaffAlert> items, {
  int unread = 1,
  int page = 1,
  int totalPages = 1,
}) => StaffAlertPage(
  items: items,
  page: page,
  totalPages: totalPages,
  totalItems: items.length,
  unreadCount: unread,
);
