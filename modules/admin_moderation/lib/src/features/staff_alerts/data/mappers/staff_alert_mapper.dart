import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';

extension StaffAlertMapper on api.AdminStaffAlert {
  /// Maps by the wire value, so a type the generated client learns later
  /// still maps (an unknown one becomes [StaffAlertType.unknown]).
  StaffAlert toEntity() => StaffAlert(
    alertId: alertId,
    type: StaffAlertType.fromValue(alertType.value),
    title: title,
    body: body,
    objectType: StaffAlertObjectType.fromValue(objectType?.value),
    objectId: objectId,
    createdAt: createdAt,
    readAt: readAt,
  );
}

extension StaffAlertPageMapper on api.AdminStaffAlertPageResponse {
  StaffAlertPage toEntity() => StaffAlertPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
    unreadCount: unreadCount,
  );
}
