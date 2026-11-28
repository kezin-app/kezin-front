import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// Who the seeded cases are assigned to after staff changed it, shared by
/// the fake queue and the fake case data source so that an assignment made
/// in a case shows in the queue (BRQ-13 4.7 case.assignee). Keys are case
/// ids and case group ids; a key with a null value is an unassigned case.
/// It stands in for the server's storage until the reports backend exists.
@lazySingleton
class FakeCaseAssignments {
  final Map<String, AdminReportStaffRef?> _changed = {};

  /// Whether [id] was changed since the app started.
  bool isChanged(String id) => _changed.containsKey(id);

  /// The assignee set for [id]; only meaningful when [isChanged].
  AdminReportStaffRef? assigneeOf(String id) => _changed[id];

  /// Sets [assignee] (null unassigns) for every id in [ids].
  void assign(Iterable<String> ids, AdminReportStaffRef? assignee) {
    for (final id in ids) {
      _changed[id] = assignee;
    }
  }
}
