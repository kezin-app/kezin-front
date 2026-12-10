import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/queue_ui_harness.dart';

const _path = '/home/moderation/alerts';

/// What each role is shown: the server addresses each alert to some roles
/// (BRQ-13 A2, A13, A14, A17: deadline alerts to every role, the user-count
/// warning and the incident countdown to the admin roles, the emergency
/// admin notice to the founder); a link is offered only to a role that may
/// open its section (BRQ-13 4.2; decision of 202.11).
typedef _Expected = ({
  int rows,
  int unread,
  int openCase,
  int openAgeReviews,
  int openIncident,
  int openUserCount,
  int markRead,
});

const Map<AdminStaffRole, _Expected> _expected = {
  AdminStaffRole.superAdmin: (
    rows: 6,
    unread: 5,
    openCase: 2,
    openAgeReviews: 1,
    openIncident: 1,
    openUserCount: 1,
    markRead: 1,
  ),
  AdminStaffRole.admin: (
    rows: 5,
    unread: 4,
    openCase: 2,
    openAgeReviews: 1,
    openIncident: 1,
    openUserCount: 1,
    markRead: 0,
  ),
  AdminStaffRole.moderator: (
    rows: 3,
    unread: 2,
    openCase: 2,
    openAgeReviews: 1,
    openIncident: 0,
    openUserCount: 0,
    markRead: 0,
  ),
  AdminStaffRole.support: (
    rows: 2,
    unread: 1,
    openCase: 2,
    openAgeReviews: 0,
    openIncident: 0,
    openUserCount: 0,
    markRead: 0,
  ),
};

void main() {
  for (final locale in queueUiLocales) {
    final l10n = moderationL10n(locale);
    final admins = {AdminStaffRole.superAdmin, AdminStaffRole.admin};
    final rules = <ShownWhen<AdminStaffRole>>[
      ShownWhen(
        'the alerts table with its title',
        brq: 'BRQ-13 A2',
        when: AdminStaffRole.values.toSet(),
        finder: () => find.text(l10n.staffAlertsTitle),
      ),
      ShownWhen(
        'Open case links',
        brq: 'BRQ-13 A2, AC3',
        when: AdminStaffRole.values.toSet(),
        finder: () => find.widgetWithText(KezinButton, l10n.staffAlertOpenCase),
      ),
      ShownWhen(
        'Open age reviews link',
        brq: 'BRQ-13 A7; BRQ-01 A14',
        when: const {
          AdminStaffRole.superAdmin,
          AdminStaffRole.admin,
          AdminStaffRole.moderator,
        },
        finder: () =>
            find.widgetWithText(KezinButton, l10n.staffAlertOpenAgeReviews),
      ),
      ShownWhen(
        'Open incident link',
        brq: 'BRQ-13 4.2, A17 (incidents: admin only)',
        when: admins,
        finder: () =>
            find.widgetWithText(KezinButton, l10n.staffAlertOpenIncident),
      ),
      ShownWhen(
        'Open user count link',
        brq: 'BRQ-13 A13 (user counter: admin only)',
        when: admins,
        finder: () =>
            find.widgetWithText(KezinButton, l10n.staffAlertOpenUserCount),
      ),
      ShownWhen(
        'the emergency admin alert (Mark as read, no link)',
        brq: 'BRQ-13 4.2, AC13 (the founder is notified)',
        when: const {AdminStaffRole.superAdmin},
        finder: () => find.widgetWithText(KezinButton, l10n.staffAlertMarkRead),
      ),
    ];
    for (final role in AdminStaffRole.values) {
      testWidgets('alerts for ${role.name} in ${locale.languageCode}', (
        tester,
      ) async {
        await pumpModerationScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );
        expectShownWhen(rules, role);
        final expected = _expected[role];
        if (expected == null) fail('no expectation for $role');
        // Rows: one unread/read status label each; the unread filter
        // segment carries the unread count.
        expect(
          find.text(l10n.staffAlertUnread),
          findsNWidgets(expected.unread),
        );
        expect(
          find.text(l10n.staffAlertRead),
          findsNWidgets(expected.rows - expected.unread),
        );
        expect(
          find.text(l10n.staffAlertsFilterUnread(expected.unread)),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(KezinButton, l10n.staffAlertOpenCase),
          findsNWidgets(expected.openCase),
        );
        expect(
          find.widgetWithText(KezinButton, l10n.staffAlertOpenAgeReviews),
          findsNWidgets(expected.openAgeReviews),
        );
        expect(
          find.widgetWithText(KezinButton, l10n.staffAlertMarkRead),
          findsNWidgets(expected.markRead),
        );
        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
