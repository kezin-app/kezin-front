import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../helpers/compliance_ui.dart';

const _home = '/home/compliance';

/// Which cards of the compliance start each role sees: the action log for
/// super admin, admin and moderator (Q-AUDITS-1); the access log and the
/// incidents for super admin and admin (BRQ-13 4.2, R7, S5; decisions of
/// 207.1 and 208.1); the legal documents, the app configuration and the
/// server configuration for every role, read-only for support
/// (Q-ADMIN-SUPPORT-1; decisions of 207.2 to 207.4).
List<ShownWhen<AdminStaffRole>> _matrix(AdminComplianceLocalizations l10n) {
  const all = AdminStaffRole.values;
  Finder card(String title) =>
      find.widgetWithText(KezinCard, title, skipOffstage: false);
  return [
    ShownWhen(
      'Action log card',
      brq: 'BRQ-13 R6, 4.2; Q-AUDITS-1',
      when: const {
        AdminStaffRole.superAdmin,
        AdminStaffRole.admin,
        AdminStaffRole.moderator,
      },
      finder: () => card(l10n.complianceEntryActionLog),
    ),
    ShownWhen(
      'Access log card',
      brq: 'BRQ-13 R7, 4.2; decision 207-1',
      when: const {AdminStaffRole.superAdmin, AdminStaffRole.admin},
      finder: () => card(l10n.complianceEntryAccessLog),
    ),
    ShownWhen(
      'Security incidents card',
      brq: 'BRQ-13 4.2, S5; decision 208-1',
      when: const {AdminStaffRole.superAdmin, AdminStaffRole.admin},
      finder: () => card(l10n.complianceEntryIncidents),
    ),
    ShownWhen(
      'Legal documents card',
      brq: 'BRQ-14 S2; decision 207-2',
      when: const {...all},
      finder: () => card(l10n.complianceEntryLegal),
    ),
    ShownWhen(
      'App configuration card',
      brq: 'BRQ-01 S9; BRQ-14 S3; decision 207-3',
      when: const {...all},
      finder: () => card(l10n.complianceEntryAppConfig),
    ),
    ShownWhen(
      'Server configuration card',
      brq: 'BRQ-04 A14; decision 207-4',
      when: const {...all},
      finder: () => card(l10n.complianceEntryServerConfig),
    ),
  ];
}

void main() {
  for (final locale in complianceLocales) {
    for (final role in AdminStaffRole.values) {
      testWidgets('home shows the cards of $role in ${locale.languageCode}', (
        tester,
      ) async {
        await pumpComplianceScreen(
          tester,
          role: role,
          path: _home,
          locale: locale,
        );

        final l10n = textsOf(locale);
        expect(find.text(l10n.complianceHomeTitle), findsOneWidget);
        expectShownWhen(_matrix(l10n), role);
        expect(
          find.text(l10n.complianceHomeEmptyTitle),
          findsNothing,
          reason: 'every role has at least one card',
        );
      });
    }
  }
}
