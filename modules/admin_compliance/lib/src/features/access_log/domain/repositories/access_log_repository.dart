import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_filter.dart';
import 'package:core/core.dart';

abstract interface class AccessLogRepository {
  /// `admin_audits_list_access_entries`, newest first. Reading it is itself
  /// logged by the server (BRQ-13 R7).
  FutureEither<LogPage<AccessLogEntry>> list({
    required AccessLogFilter filter,
    required int page,
    int limit = LogRules.pageSize,
  });
}
