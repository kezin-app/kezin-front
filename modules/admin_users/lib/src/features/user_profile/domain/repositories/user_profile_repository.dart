import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:core/core.dart';

abstract class UserProfileRepository {
  /// `admin_users_get_user`. The server writes the access-log entry. Fails
  /// with a core `Failure`; a `403` is `Failure.isForbidden`.
  FutureEither<UserProfile> getProfile({
    required String userId,
    required UserAccessReason accessReason,
    String? caseId,
  });

  /// One list of the profile from its owning module's operation; 1-based
  /// [page].
  FutureEither<UserTabPage> loadTab({
    required String userId,
    required UserProfileTab tab,
    required int page,
  });
}
