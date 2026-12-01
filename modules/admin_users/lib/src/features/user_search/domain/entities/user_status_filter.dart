import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';

/// The status group of the user filter (BRQ-13 S3 step 1): all statuses,
/// the active ones, or the blocked ones, which are the suspended and the
/// banned (`KezinAdminUserFilterContent`).
enum UserStatusFilter {
  all,
  active,
  blocked;

  /// The statuses sent as `status`; empty for [all].
  List<AdminUserStatus> get statuses => switch (this) {
    all => const [],
    active => const [AdminUserStatus.active],
    blocked => const [AdminUserStatus.suspended, AdminUserStatus.banned],
  };
}
