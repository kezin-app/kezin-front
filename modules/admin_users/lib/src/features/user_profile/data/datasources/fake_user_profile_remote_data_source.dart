import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_users/src/common/data/fakes/fake_user_seed.dart';
import 'package:admin_users/src/common/data/fakes/fake_users_store.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded stand-in for `admin_users_get_user` and the profile's lists
/// until their backends exist. It plays the server's privacy rules (BRQ-13
/// R7, AC8, Q-ADMIN-USERS-3): admin and super admin get the `full` view
/// (full phone, consents), a moderator with a `case_id` the `case_linked`
/// view (masked phone, consents), a moderator without one and support the
/// `basic` view (masked phone, no consents). An unknown user is
/// `USER_NOT_FOUND`; the case id `unlinked-case` is
/// `ADMIN_CASE_LINK_INVALID`. User 1 has rows in every list (25 joined
/// events, two pages), user 2 has none, the others a few.
@Singleton(as: UserProfileRemoteDataSource)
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

  @override
  Future<AdminUserProfileResponse> getUser({
    required String userId,
    required AdminUserAccessReason accessReason,
    String? caseId,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final role = _session.currentStaff?.role;
    if (role == null) {
      throw _error('/v1/admin/users/$userId', 401, 'UNAUTHORIZED');
    }
    final number = _numberOf(userId);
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

  @override
  Future<UserTabPage> loadTab({
    required String userId,
    required UserProfileTab tab,
    required int page,
    required int limit,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final number = _numberOf(userId);
    if (number == null) {
      throw _error('/v1/admin/users/$userId', 404, 'USER_NOT_FOUND');
    }
    final now = _now().toUtc();
    final total = switch (number) {
      2 => 0,
      1 => tab == UserProfileTab.eventsJoined ? 25 : 3,
      _ => number % 3,
    };
    final first = (page - 1) * limit;
    final rows = [
      for (var i = first; i < total && i < first + limit; i++)
        UserTabRow(
          id: '${tab.name}-$i',
          title: switch (tab) {
            UserProfileTab.blocksBy ||
            UserProfileTab.blocksAgainst => 'Person ${i + 1}',
            UserProfileTab.reportsBy ||
            UserProfileTab.reportsAgainst => 'KZ-2026-${100000 + i}',
            UserProfileTab.moderationHistory => 'warn',
            _ => 'Meetup ${i + 1}',
          },
          subtitle: switch (tab) {
            UserProfileTab.reportsBy ||
            UserProfileTab.reportsAgainst => 'Event ${i + 1}',
            UserProfileTab.moderationHistory => 'Rule P${i + 1}',
            _ => null,
          },
          status: switch (tab) {
            UserProfileTab.reportsBy ||
            UserProfileTab.reportsAgainst => 'received',
            UserProfileTab.moderationHistory => 'active',
            UserProfileTab.eventsOrganized => 'published',
            UserProfileTab.eventsJoined => 'going',
            _ => null,
          },
          at: now.subtract(Duration(days: i + 1)),
        ),
    ];
    return UserTabPage(
      rows: rows,
      page: page,
      totalPages: total == 0 ? 1 : (total / limit).ceil(),
      totalItems: total,
    );
  }

  static int? _numberOf(String userId) {
    for (var i = 1; i <= 26; i++) {
      if (FakeUserSeed.idOf(i) == userId) return i;
    }
    return null;
  }

  DioException _error(String path, int status, String code) =>
      fakeAdminApiError(
        path: path,
        method: 'GET',
        statusCode: status,
        errorCode: code,
      );
}
