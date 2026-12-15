import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_profile/domain/analytics/user_profile_events.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_request.dart';
import 'package:admin_users/src/features/user_profile/domain/repositories/user_profile_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Opens the profile of a user (BRQ-13 S3 step 2, R7, AC8). Every role may
/// read it; with nobody signed in it fails as unauthorized without a
/// request. An access reason is required: from a case it is case review
/// and the `case_id` is sent; otherwise staff must have chosen one, and
/// without it nothing is requested (`VALIDATION_ERROR`). The server decides
/// how much the answer holds and stays the authority (`403`). The use case
/// only tells the screen whether the role may start a moderation action.
@lazySingleton
class GetUserProfileUseCase
    extends UseCase<OpenedUserProfile, UserProfileRequest> {
  GetUserProfileUseCase(this._repository, this._session);

  final UserProfileRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<OpenedUserProfile> call(UserProfileRequest params) async {
    final source = '$runtimeType.call';
    final staff = _session.currentStaff;
    if (staff == null) return Left(UnauthorizedFailure(source: source));
    final userId = params.userId.trim();
    final caseId = params.caseId?.trim();
    final fromCase = caseId != null && caseId.isNotEmpty;
    final reason = fromCase ? UserAccessReason.caseReview : params.accessReason;
    if (userId.isEmpty || reason == null) {
      return Left(
        AdminApiFailure(
          source: source,
          statusCode: 422,
          errorCode: 'VALIDATION_ERROR',
          details: const FailureDetails(statusCode: 422),
        ),
      );
    }
    final result = await _repository.getProfile(
      userId: userId,
      accessReason: reason,
      caseId: fromCase ? caseId : null,
    );
    final properties = {
      'access_reason': reason.name,
      'from_case': fromCase,
    };
    unawaited(
      Analytics.track(
        result.fold(
          (failure) => GetUserProfileUseCaseEvent.failure(
            properties: {
              ...properties,
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
          (profile) => GetUserProfileUseCaseEvent.success(
            properties: {...properties, 'view': profile.level.name},
          ),
        ),
      ),
    );
    return result.map(
      (profile) => OpenedUserProfile(
        profile: profile,
        canApplyAction: staff.role != AdminStaffRole.support,
        canOpenDataRequests: staff.role != AdminStaffRole.moderator,
        canManageHolds: staff.role != AdminStaffRole.support,
        canSetCommercial: staff.role != AdminStaffRole.support,
        canOpenCases: AdminSection.moderation.isAvailableTo(staff.role),
        canOpenEvents: AdminSection.events.isAvailableTo(staff.role),
      ),
    );
  }
}
