import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:equatable/equatable.dart';

/// What `admin_users_get_user` needs: the user, the access reason and the
/// case the profile is opened from, if any (BRQ-13 R7).
final class UserProfileRequest extends Equatable {
  const UserProfileRequest({
    required this.userId,
    this.accessReason,
    this.caseId,
  });

  final String userId;

  /// Chosen by staff; ignored when [caseId] is set (a case means case
  /// review).
  final UserAccessReason? accessReason;
  final String? caseId;

  @override
  List<Object?> get props => [userId, accessReason, caseId];
}
