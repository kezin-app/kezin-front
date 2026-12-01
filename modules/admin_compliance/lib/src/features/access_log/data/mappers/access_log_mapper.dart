import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/common/data/mappers/log_actor_mapper.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';

extension AccessLogEntryMapper on api.AdminAuditAccessEntry {
  /// Maps the kind by its wire value, so a kind the generated client learns
  /// later still maps (an unknown one becomes [AccessKind.unknown]).
  AccessLogEntry toEntity() => AccessLogEntry(
    entryId: entryId,
    occurredAt: occurredAt,
    actor: actor.toEntity(),
    kind: AccessKind.fromValue(accessKind.value),
    objectType: objectType,
    objectId: objectId,
    reason: reason,
    caseId: caseId,
    purgeAfter: purgeAfter,
  );
}

extension AccessLogPageMapper on api.AdminAuditAccessEntryPageResponse {
  LogPage<AccessLogEntry> toEntity() => LogPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
