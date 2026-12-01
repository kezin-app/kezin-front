import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/common/data/mappers/log_actor_mapper.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';

extension ActionLogEntryMapper on api.AdminAuditActionEntry {
  ActionLogEntry toEntity() => ActionLogEntry(
    entryId: entryId,
    occurredAt: occurredAt,
    actor: actor.toEntity(),
    action: action,
    module: module,
    objectType: objectType,
    objectId: objectId,
    caseId: caseId,
    ruleCode: ruleCode,
    reason: reason,
    evidenceRef: evidenceRef,
    authorityOrderRef: authorityOrderRef,
    details: details,
    requestId: requestId,
    entryHash: entryHash,
  );
}

extension ActionLogPageMapper on api.AdminAuditActionEntryPageResponse {
  LogPage<ActionLogEntry> toEntity() => LogPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
