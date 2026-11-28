import 'package:admin_moderation/src/features/queue/domain/entities/queue_filter.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_page.dart';
import 'package:core/core.dart';

abstract class QueueRepository {
  /// `admin_reports_list_queue` sorted by the legal deadline, nearest first
  /// (BRQ-13 S1 step 2), so overdue items lead. [assigneeStaffId] narrows to
  /// one staff member's items. Fails with a core `Failure`; a `403` is
  /// `Failure.isForbidden`.
  FutureEither<QueuePage> listQueue({
    required QueueFilter filter,
    required int page,
    String? assigneeStaffId,
  });
}
