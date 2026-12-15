import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';

import 'user_fixtures.dart';

const fixtureStats = UserStats(
  eventsCreated: 3,
  eventsHeld: 2,
  eventsAttended: 9,
  cancellations90d: 1,
  attendanceRatePercent: 88,
  reliabilityPercent: 95,
  reliabilityConfirmationsCounted: 12,
  reliabilityRestricted: false,
);

List<UserConsent> fixtureConsents() => [
  for (final type in UserConsentType.values)
    UserConsent(
      type: type,
      granted: type != UserConsentType.c5,
      recordedAt: fixtureNow,
      documents: [
        UserConsentDocument(
          documentType: 'privacy_policy',
          version: '2.${type.index}',
        ),
      ],
    ),
];

UserProfile profileOf(
  UserPrivacyLevel level, {
  String? caseId,
  AdminUserStatus status = AdminUserStatus.active,
  bool isCommercial = false,
  UserCommercialSetBy? commercialSetBy,
}) => UserProfile(
  userId: 'user-1',
  level: level,
  displayName: 'Aigerim S.',
  status: status,
  phone: level.showsFullPhone ? '+77010000001' : null,
  phoneLast4: level.showsFullPhone ? null : '0001',
  signInMethods: const [UserSignInMethod.sms, UserSignInMethod.google],
  phoneVerified: true,
  isCommercial: isCommercial,
  commercialSetBy: commercialSetBy,
  createdAt: fixtureNow,
  stats: fixtureStats,
  legalHolds: [
    UserLegalHold(
      holdId: 'h1',
      reason: 'Authority request',
      placedAt: fixtureNow,
      placedBy: 'Admin A.',
    ),
  ],
  consents: level.showsConsents ? fixtureConsents() : const [],
  linkedCaseId: level == UserPrivacyLevel.caseLinked ? caseId : null,
);

UserTabPage tabPage(
  List<String> titles, {
  int page = 1,
  int totalPages = 1,
}) => UserTabPage(
  rows: [
    for (final title in titles)
      UserTabRow(
        id: title,
        title: title,
        subtitle: 'Sub $title',
        status: 'going',
        at: fixtureNow,
      ),
  ],
  page: page,
  totalPages: totalPages,
  totalItems: titles.length,
);
