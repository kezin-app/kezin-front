import 'package:admin_compliance/src/common/domain/entities/log_actor.dart';
import 'package:equatable/equatable.dart';

/// What was looked at or done with personal data
/// (`AdminAuditAccessKind`, BRQ-13 4.7 accessLog). A kind this app does not
/// know yet is [unknown]: the entry still shows with the server's values.
enum AccessKind {
  profileView('profile_view'),
  caseView('case_view'),
  eventView('event_view'),
  blocksView('blocks_view'),
  invitationFileView('invitation_file_view'),
  phoneSearch('phone_search'),
  dataExport('data_export'),
  deletion('deletion'),
  csvExport('csv_export'),
  accessLogView('access_log_view'),
  unknown('');

  const AccessKind(this.value);

  final String value;

  static AccessKind fromValue(String value) => values.firstWhere(
    (kind) => kind.value == value && kind != unknown,
    orElse: () => unknown,
  );
}

/// One entry of the access log: a full-profile view, case view, export or
/// deletion with its actor, time, object and reason (BRQ-13 R7). The log is
/// append-only; the server removes entries from [purgeAfter] on.
final class AccessLogEntry extends Equatable {
  const AccessLogEntry({
    required this.entryId,
    required this.occurredAt,
    required this.actor,
    required this.kind,
    required this.objectType,
    required this.purgeAfter,
    this.objectId,
    this.reason,
    this.caseId,
  });

  final String entryId;
  final DateTime occurredAt;
  final LogActor actor;
  final AccessKind kind;
  final String objectType;
  final String? objectId;

  /// The reason the actor gave; null for an entry that needs none.
  final String? reason;
  final String? caseId;

  /// The date (`yyyy-MM-dd`) from which the entry is removed (12 months).
  final String purgeAfter;

  @override
  List<Object?> get props => [
    entryId,
    occurredAt,
    actor,
    kind,
    objectType,
    objectId,
    reason,
    caseId,
    purgeAfter,
  ];
}
