import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/data/mappers/admin_user_status_mapper.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';

extension UserAccessReasonApiMapper on UserAccessReason {
  AdminUserAccessReason toApi() => switch (this) {
    UserAccessReason.caseReview => AdminUserAccessReason.caseReview,
    UserAccessReason.dataSubjectRequest =>
      AdminUserAccessReason.dataSubjectRequest,
    UserAccessReason.authorityRequest => AdminUserAccessReason.authorityRequest,
    UserAccessReason.userSupport => AdminUserAccessReason.userSupport,
    UserAccessReason.legalHoldReview => AdminUserAccessReason.legalHoldReview,
  };
}

extension UserProfileResponseMapper on AdminUserProfileResponse {
  /// Maps the three views of the contract (`full`, `case_linked`, `basic`)
  /// to one entity; what a view does not carry stays empty.
  UserProfile toEntity() => switch (this) {
    final AdminUserProfileFullView v => _build(
      level: UserPrivacyLevel.full,
      userId: v.userId,
      displayName: v.displayName,
      status: v.status,
      statusUntil: v.statusUntil,
      statusReason: v.statusReason,
      signInMethods: v.signInMethods,
      phoneVerified: v.phoneVerified,
      isCommercial: v.isCommercial,
      commercialSetBy: v.commercialSetBy,
      createdAt: v.createdAt,
      deletionDueOn: v.deletionDueOn,
      stats: v.stats,
      legalHolds: v.legalHolds,
      phone: v.phone,
      consents: v.consents,
    ),
    final AdminUserProfileCaseLinkedView v => _build(
      level: UserPrivacyLevel.caseLinked,
      userId: v.userId,
      displayName: v.displayName,
      status: v.status,
      statusUntil: v.statusUntil,
      statusReason: v.statusReason,
      signInMethods: v.signInMethods,
      phoneVerified: v.phoneVerified,
      isCommercial: v.isCommercial,
      commercialSetBy: v.commercialSetBy,
      createdAt: v.createdAt,
      deletionDueOn: v.deletionDueOn,
      stats: v.stats,
      legalHolds: v.legalHolds,
      phoneLast4: v.phoneLast4,
      consents: v.consents,
      linkedCaseId: v.linkedCaseId,
    ),
    final AdminUserProfileBasicView v => _build(
      level: UserPrivacyLevel.basic,
      userId: v.userId,
      displayName: v.displayName,
      status: v.status,
      statusUntil: v.statusUntil,
      statusReason: v.statusReason,
      signInMethods: v.signInMethods,
      phoneVerified: v.phoneVerified,
      isCommercial: v.isCommercial,
      commercialSetBy: v.commercialSetBy,
      createdAt: v.createdAt,
      deletionDueOn: v.deletionDueOn,
      stats: v.stats,
      legalHolds: v.legalHolds,
      phoneLast4: v.phoneLast4,
    ),
  };

  static UserProfile _build({
    required UserPrivacyLevel level,
    required String userId,
    required String? displayName,
    required AccountStatus status,
    required DateTime? statusUntil,
    required String? statusReason,
    required List<AdminUserSignInMethod> signInMethods,
    required bool phoneVerified,
    required bool isCommercial,
    required AdminUserProfileBasicViewCommercialSetBy? commercialSetBy,
    required DateTime createdAt,
    required String? deletionDueOn,
    required AdminUserStats stats,
    required List<AdminLegalHoldResponse> legalHolds,
    String? phone,
    String? phoneLast4,
    List<AdminUserConsentRecord> consents = const [],
    String? linkedCaseId,
  }) {
    // The server never sends a full phone below the `full` view; the last
    // four digits are derived here only for the full view's own masking.
    final last4 =
        phoneLast4 ??
        (phone != null && phone.length >= 4
            ? phone.substring(phone.length - 4)
            : null);
    return UserProfile(
      userId: userId,
      level: level,
      displayName: displayName,
      status: status.toEntity(),
      statusUntil: statusUntil,
      statusReason: statusReason,
      phone: phone,
      phoneLast4: last4,
      signInMethods: [
        for (final method in signInMethods)
          switch (method) {
            AdminUserSignInMethod.sms => UserSignInMethod.sms,
            AdminUserSignInMethod.apple => UserSignInMethod.apple,
            AdminUserSignInMethod.google => UserSignInMethod.google,
          },
      ],
      phoneVerified: phoneVerified,
      isCommercial: isCommercial,
      commercialSetBy: switch (commercialSetBy) {
        AdminUserProfileBasicViewCommercialSetBy.user =>
          UserCommercialSetBy.user,
        AdminUserProfileBasicViewCommercialSetBy.moderator =>
          UserCommercialSetBy.moderator,
        null => null,
      },
      createdAt: createdAt,
      deletionDueOn: deletionDueOn,
      stats: UserStats(
        eventsCreated: stats.eventsCreated,
        eventsHeld: stats.eventsHeld,
        eventsAttended: stats.eventsAttended,
        cancellations90d: stats.cancellations90d,
        attendanceRatePercent: stats.attendanceRatePercent,
        reliabilityPercent: stats.reliabilityPercent,
        reliabilityConfirmationsCounted: stats.reliabilityConfirmationsCounted,
        reliabilityRestricted: stats.reliabilityRestricted,
      ),
      legalHolds: [
        for (final hold in legalHolds)
          UserLegalHold(
            holdId: hold.holdId,
            reason: hold.reason,
            placedAt: hold.placedAt,
            placedBy: hold.placedBy.displayName,
            releasedAt: hold.releasedAt,
          ),
      ],
      consents: [
        for (final consent in consents)
          UserConsent(
            type: switch (consent.consentType) {
              AdminUserConsentRecordConsentType.c1 => UserConsentType.c1,
              AdminUserConsentRecordConsentType.c2 => UserConsentType.c2,
              AdminUserConsentRecordConsentType.c5 => UserConsentType.c5,
            },
            granted: consent.granted,
            recordedAt: consent.recordedAt,
            documents: [
              for (final document in consent.documents)
                UserConsentDocument(
                  documentType: document.documentType.value,
                  version: document.version,
                ),
            ],
          ),
      ],
      linkedCaseId: linkedCaseId,
    );
  }
}
