// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_users_store.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for `admin_users_get_user`
/// (tests only). It plays the
/// server's privacy rules (BRQ-13 R7, AC8, Q-ADMIN-USERS-3): admin and super
/// admin get the `full` view (full phone, consents), a moderator with a
/// `case_id` the `case_linked` view (masked phone, consents), a moderator
/// without one and support the `basic` view (masked phone, no consents). An
/// unknown user is `USER_NOT_FOUND`; the case id `unlinked-case` is
/// `ADMIN_CASE_LINK_INVALID`.
class FakeUserProfileRemoteDataSource implements UserProfileRemoteDataSource {
  FakeUserProfileRemoteDataSource(
    AdminStaffSessionContract session,
    FakeUsersStore store,
  ) : this.withClock(
        session,
        DateTime.now,
        delay: const Duration(milliseconds: 300),
        store: store,
      );

  @visibleForTesting
  FakeUserProfileRemoteDataSource.withClock(
    this._session,
    this._now, {
    this.delay = Duration.zero,
    FakeUsersStore? store,
  }) : _store = store ?? FakeUsersStore.withClock(_now);

  final FakeUsersStore _store;

  final AdminStaffSessionContract _session;
  final DateTime Function() _now;
  final Duration delay;

  static const unlinkedCaseId = 'unlinked-case';

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'users.get';

  @override
  Future<AdminUserProfileResponse> getUser({
    required String userId,
    required AdminUserAccessReason accessReason,
    String? caseId,
  }) async {
    await FakeCallControl.instance.enter(getOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final role = _session.currentStaff?.role;
    if (role == null) {
      throw _error('/v1/admin/users/$userId', 401, 'UNAUTHORIZED');
    }
    final number = numberOf(userId);
    if (number == null) {
      throw _error('/v1/admin/users/$userId', 404, 'USER_NOT_FOUND');
    }
    if (caseId != null && caseId == unlinkedCaseId) {
      throw _error('/v1/admin/users/$userId', 422, 'ADMIN_CASE_LINK_INVALID');
    }
    final now = _now().toUtc();
    final user = FakeUserSeed.seed(now)[number - 1];
    final phone = user.phone;
    final holds = _store.holdsOf(userId);
    final badge = _store.badgeOf(userId);
    final setBy = switch (badge.commercialSetBy) {
      AdminUserCommercialBadgeResponseCommercialSetBy.user =>
        AdminUserProfileBasicViewCommercialSetBy.user,
      AdminUserCommercialBadgeResponseCommercialSetBy.moderator =>
        AdminUserProfileBasicViewCommercialSetBy.moderator,
      null => null,
    };
    final stats = AdminUserStats(
      eventsCreated: number % 4,
      eventsHeld: number % 3,
      eventsAttended: number * 2,
      cancellations90d: number % 2,
      attendanceRatePercent: number == 2 ? null : 90,
      reliabilityPercent: number == 2 ? null : 100 - number,
      reliabilityConfirmationsCounted: number * 2,
      reliabilityRestricted: number == 7,
    );
    final consents = [
      for (final type in AdminUserConsentRecordConsentType.values)
        AdminUserConsentRecord(
          consentType: type,
          granted: type != AdminUserConsentRecordConsentType.c5,
          documents: [
            AdminUserConsentDocument(
              documentType: switch (type) {
                AdminUserConsentRecordConsentType.c1 =>
                  LegalDocumentType.personalDataConsent,
                AdminUserConsentRecordConsentType.c2 =>
                  LegalDocumentType.consentC2Location,
                AdminUserConsentRecordConsentType.c5 =>
                  LegalDocumentType.consentC5Marketing,
              },
              version: '1.${type.index}',
            ),
          ],
          method: AdminUserConsentRecordMethod.registration,
          recordedAt: user.createdAt,
        ),
    ];
    final signIn = [
      AdminUserSignInMethod.sms,
      if (number.isEven) AdminUserSignInMethod.google,
    ];
    final effective =
        role == AdminStaffRole.admin || role == AdminStaffRole.superAdmin
        ? 'full'
        : role == AdminStaffRole.moderator && caseId != null
        ? 'case_linked'
        : 'basic';
    final last4 = phone?.substring(phone.length - 4);
    return switch (effective) {
      'full' => AdminUserProfileFullView(
        userId: userId,
        displayName: user.displayName,
        avatar: null,
        cover: null,
        role: AdminUserRole.user,
        status: user.status,
        statusUntil: null,
        statusReason: null,
        statusCaseId: null,
        city: null,
        interfaceLanguage: AdminUserProfileBasicViewInterfaceLanguage.system,
        isCommercial: badge.isCommercial,
        commercialSetBy: setBy,
        signInMethods: signIn,
        phoneVerified: phone != null,
        deletionDueOn: user.status == AccountStatus.deletionRequested
            ? '2026-12-30'
            : null,
        createdAt: user.createdAt,
        stats: stats,
        legalHolds: holds,
        phone: phone,
        consents: consents,
      ),
      'case_linked' => AdminUserProfileCaseLinkedView(
        userId: userId,
        displayName: user.displayName,
        avatar: null,
        cover: null,
        role: AdminUserRole.user,
        status: user.status,
        statusUntil: null,
        statusReason: null,
        statusCaseId: null,
        city: null,
        interfaceLanguage: AdminUserProfileBasicViewInterfaceLanguage.system,
        isCommercial: badge.isCommercial,
        commercialSetBy: setBy,
        signInMethods: signIn,
        phoneVerified: phone != null,
        deletionDueOn: null,
        createdAt: user.createdAt,
        stats: stats,
        legalHolds: holds,
        phoneLast4: last4,
        consents: consents,
        linkedCaseId: caseId ?? '',
      ),
      _ => AdminUserProfileBasicView(
        userId: userId,
        displayName: user.displayName,
        avatar: null,
        cover: null,
        role: AdminUserRole.user,
        status: user.status,
        statusUntil: null,
        statusReason: null,
        statusCaseId: null,
        city: null,
        interfaceLanguage: AdminUserProfileBasicViewInterfaceLanguage.system,
        isCommercial: badge.isCommercial,
        commercialSetBy: setBy,
        signInMethods: signIn,
        phoneVerified: phone != null,
        deletionDueOn: null,
        createdAt: user.createdAt,
        stats: stats,
        legalHolds: holds,
        phoneLast4: last4,
      ),
    };
  }

  /// The seed number of [userId], or `null` for a user outside the seed.
  static int? numberOf(String userId) {
    for (var i = 1; i <= 26; i++) {
      if (FakeUserSeed.idOf(i) == userId) return i;
    }
    return null;
  }

  DioException _error(String path, int status, String code) =>
      fakeAdminApiError(
        path: path,
        statusCode: status,
        errorCode: code,
      );
}
