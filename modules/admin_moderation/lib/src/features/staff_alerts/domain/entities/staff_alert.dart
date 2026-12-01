import 'package:equatable/equatable.dart';

/// What an alert is about (`AdminStaffAlertType`). A type this app does not
/// know yet is [unknown]: the alert still shows with the server's title.
enum StaffAlertType {
  caseDeadline80('case_deadline_80'),
  caseOverdue('case_overdue'),
  emergencyAdminActivity('emergency_admin_activity'),
  dailyUsersThreshold('daily_users_threshold'),
  incidentRegistered('incident_registered'),
  incidentDeadline75('incident_deadline_75'),
  incidentOverdue('incident_overdue'),
  deletionDueSoon('deletion_due_soon'),
  staffAccountLocked('staff_account_locked'),
  ageReviewQueued('age_review_queued'),
  auditChainMismatch('audit_chain_mismatch'),
  unknown('');

  const StaffAlertType(this.value);

  final String value;

  static StaffAlertType fromValue(String value) => values.firstWhere(
    (type) => type.value == value && type != unknown,
    orElse: () => unknown,
  );
}

/// The kind of object an alert points at (`AdminStaffAlert.object_type`).
enum StaffAlertObjectType {
  caseItem('case'),
  caseGroup('case_group'),
  incident('incident'),
  user('user'),
  deletion('deletion'),
  staffAccount('staff_account'),
  auditEntry('audit_entry'),
  kzUserCount('kz_user_count');

  const StaffAlertObjectType(this.value);

  final String value;

  static StaffAlertObjectType? fromValue(String? value) {
    for (final type in values) {
      if (type.value == value) return type;
    }
    return null;
  }
}

/// Where an alert leads, once the use case has checked that the role may
/// open it. The screen turns it into an admin route contract and shows the
/// link only while the registry can open it.
enum StaffAlertLink {
  caseItem,
  caseGroup,
  incident,
  user,
  userCount,
  ageReviews,
}

/// An alert addressed to the signed-in staff member (BRQ-13 A2, A13, A14,
/// A17). The title and body come from the server in the interface language
/// and hold no phone number.
class StaffAlert extends Equatable {
  const StaffAlert({
    required this.alertId,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.objectType,
    this.objectId,
    this.readAt,
    this.link,
  });

  final String alertId;
  final StaffAlertType type;
  final String title;
  final String body;
  final StaffAlertObjectType? objectType;
  final String? objectId;
  final DateTime createdAt;
  final DateTime? readAt;

  /// Where the alert leads for the signed-in role; null when it leads
  /// nowhere or the role cannot open the section (shown without a link).
  final StaffAlertLink? link;

  bool get isUnread => readAt == null;

  StaffAlert withLink(StaffAlertLink? link) => StaffAlert(
    alertId: alertId,
    type: type,
    title: title,
    body: body,
    createdAt: createdAt,
    objectType: objectType,
    objectId: objectId,
    readAt: readAt,
    link: link,
  );

  @override
  List<Object?> get props => [
    alertId,
    type,
    title,
    body,
    objectType,
    objectId,
    createdAt,
    readAt,
    link,
  ];
}

/// One page of alerts, newest first, with the unread count of the signed-in
/// staff member.
class StaffAlertPage extends Equatable {
  const StaffAlertPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    required this.unreadCount,
  });

  final List<StaffAlert> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;
  final int unreadCount;

  @override
  List<Object?> get props => [items, page, totalPages, totalItems, unreadCount];
}

/// Paging of the alert list.
abstract final class StaffAlertRules {
  static const pageSize = 20;
}
