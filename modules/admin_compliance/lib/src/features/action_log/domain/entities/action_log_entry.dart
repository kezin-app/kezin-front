import 'package:admin_compliance/src/common/domain/entities/log_actor.dart';
import 'package:equatable/equatable.dart';

/// One entry of the staff action log (`AdminAuditActionEntry`). The log is
/// append-only: nothing here is edited or deleted (BRQ-13 R6, AC6). The
/// [entryHash] chains the entry to the one before it (D-28).
final class ActionLogEntry extends Equatable {
  const ActionLogEntry({
    required this.entryId,
    required this.occurredAt,
    required this.actor,
    required this.action,
    required this.module,
    required this.objectType,
    required this.entryHash,
    this.objectId,
    this.caseId,
    this.ruleCode,
    this.reason,
    this.evidenceRef,
    this.authorityOrderRef,
    this.details = const {},
    this.requestId,
  });

  final String entryId;
  final DateTime occurredAt;
  final LogActor actor;

  /// A dotted code, for example `reports.moderation_action.applied`.
  final String action;
  final String module;
  final String objectType;
  final String? objectId;
  final String? caseId;
  final String? ruleCode;
  final String? reason;
  final String? evidenceRef;
  final String? authorityOrderRef;

  /// What the server recorded for the action; shown as it is.
  final Map<String, Object?> details;
  final String? requestId;
  final String entryHash;

  @override
  List<Object?> get props => [
    entryId,
    occurredAt,
    actor,
    action,
    module,
    objectType,
    objectId,
    caseId,
    ruleCode,
    reason,
    evidenceRef,
    authorityOrderRef,
    details,
    requestId,
    entryHash,
  ];
}
