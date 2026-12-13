import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_compliance/src/common/config/constants/admin_compliance_navigation_paths.dart';
import 'package:admin_compliance/src/common/presentation/extensions/log_code_labels_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/log_object_path.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

/// BRQ-13 R6: a log entry reads in the staff member's language and leads to
/// the object it is about.
void main() {
  test('an object with a page is linked, others are not', () {
    expect(
      logObjectPath('user', 'u-1', caseId: 'c-1'),
      AdminUsersPaths.profileOf('u-1', caseId: 'c-1'),
    );
    expect(logObjectPath('event', 'e-1'), AdminEventsPaths.eventOf('e-1'));
    expect(
      logObjectPath('report_case', 'c-1'),
      AdminModerationPaths.caseOf('c-1'),
    );
    expect(
      logObjectPath('legal_document_version', 'v-1'),
      AdminComplianceNavigationPaths.legalDocumentOf('v-1'),
    );
    expect(logObjectPath('place', 'p-1'), '/home/places/p-1');
    expect(logObjectPath('app_config', 'x'), isNull);
    expect(logObjectPath('user', null), isNull);
  });

  test('the case is linked only when the object is not the case itself', () {
    expect(logCasePath('user', 'c-1'), AdminModerationPaths.caseOf('c-1'));
    expect(logCasePath('report_case', 'c-1'), isNull);
    expect(logCasePath('user', null), isNull);
  });

  test('a known action code has a name, an unknown one stays as sent', () {
    for (final locale in AdminComplianceLocalizations.supportedLocales) {
      final l10n = lookupAdminComplianceLocalizations(locale);
      expect(
        l10n.logActionName('places.place.update'),
        isNot('places.place.update'),
        reason: locale.languageCode,
      );
      expect(l10n.logActionName('new.code'), 'new.code');
    }
  });

  test('one listed user is not "1 listed users"', () {
    final l10n = lookupAdminComplianceLocalizations(const Locale('en'));
    expect(
      l10n.incidentNotifyConfirmAudienceListed(1),
      isNot(contains('users')),
    );
  });
}
