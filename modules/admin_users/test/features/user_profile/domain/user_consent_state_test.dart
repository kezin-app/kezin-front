import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/profile_fixtures.dart';

/// The profile shows each consent as it stands, the latest record of its
/// type, and keeps the records before it (BRQ-13 S3 step 2).
void main() {
  UserConsent record(int day, {required bool granted, String version = '1'}) =>
      UserConsent(
        type: UserConsentType.c2,
        granted: granted,
        recordedAt: DateTime.utc(2026, 11, day),
        documents: [
          UserConsentDocument(
            documentType: 'consent_c2_location',
            version: version,
          ),
        ],
      );

  UserConsentState c2(List<UserConsent> history) {
    final base = profileOf(UserPrivacyLevel.full);
    final profile = UserProfile(
      userId: base.userId,
      level: base.level,
      status: base.status,
      signInMethods: base.signInMethods,
      phoneVerified: base.phoneVerified,
      isCommercial: base.isCommercial,
      createdAt: base.createdAt,
      stats: base.stats,
      legalHolds: const [],
      consents: history,
    );
    return profile.consentStates.singleWhere(
      (state) => state.type == UserConsentType.c2,
    );
  }

  test('all three consents are listed, also without a record', () {
    final profile = profileOf(UserPrivacyLevel.full);

    expect(
      profile.consentStates.map((state) => state.type),
      UserConsentType.values,
    );
    final none = c2(const []);
    expect(none.granted, isFalse);
    expect(none.withdrawn, isFalse);
    expect(none.recordedAt, isNull);
    expect(none.documents, isEmpty);
  });

  test('the latest record wins, whatever the order of the history', () {
    final state = c2([
      record(9, granted: false, version: '2'),
      record(2, granted: true),
    ]);

    expect(state.granted, isFalse);
    expect(state.withdrawn, isTrue);
    expect(state.recordedAt, DateTime.utc(2026, 11, 9));
    expect(state.documents.single.version, '2');
  });

  test('a consent given again is given', () {
    final state = c2([
      record(1, granted: true),
      record(2, granted: false),
      record(3, granted: true, version: '3'),
    ]);

    expect(state.granted, isTrue);
    expect(state.withdrawn, isFalse);
    expect(state.documents.single.version, '3');
  });

  test('the earlier records are kept, the newest first', () {
    final state = c2([
      record(1, granted: false),
      record(3, granted: false, version: '3'),
      record(2, granted: true, version: '2'),
      record(4, granted: true, version: '4'),
    ]);

    expect(state.documents.single.version, '4');
    expect(
      state.earlier.map((record) => record.documents.single.version),
      ['3', '2', '1'],
    );
    // Withdrawn only after it had been given.
    expect(
      state.earlier.map((record) => record.withdrawn),
      [true, false, false],
    );
  });

  test('one record has no earlier ones', () {
    expect(c2([record(1, granted: true)]).earlier, isEmpty);
  });
}
