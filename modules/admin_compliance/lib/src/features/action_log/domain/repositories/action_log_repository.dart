import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:core/core.dart';

abstract interface class ActionLogRepository {
  /// `admin_audits_list_action_entries`, newest first.
  FutureEither<LogPage<ActionLogEntry>> list({
    required ActionLogFilter filter,
    required int page,
    int limit = LogRules.pageSize,
  });

  /// `admin_audits_get_action_entry`.
  FutureEither<ActionLogEntry> get(String entryId);
}
