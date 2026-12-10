import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/queue_ui_harness.dart';

const _path = '/home/moderation/age-reviews';

void main() {
  for (final locale in queueUiLocales) {
    final l10n = moderationL10n(locale);
    // BRQ-13 4.2 and R11 (Support is read-only), BRQ-01 A14: every role
    // opens the list; only the roles that act see the decision column and
    // the two decision buttons of an open review (decision of 202.9).
    final rules = <ShownWhen<AdminStaffRole>>[
      ShownWhen(
        'the review table with its title',
        brq: 'BRQ-01 A14, BRQ-13 A7',
        when: AdminStaffRole.values.toSet(),
        finder: () => find.text(l10n.ageReviewsTitle),
      ),
      ShownWhen(
        'the Actions column',
        brq: 'BRQ-13 4.2 (Support cannot apply any action)',
        when: const {
          AdminStaffRole.superAdmin,
          AdminStaffRole.admin,
          AdminStaffRole.moderator,
        },
        finder: () => find.text(l10n.ageReviewsColumnActions),
      ),
      ShownWhen(
        'Keep refusal buttons',
        brq: 'BRQ-13 4.2, R11; BRQ-01 A14',
        when: const {
          AdminStaffRole.superAdmin,
          AdminStaffRole.admin,
          AdminStaffRole.moderator,
        },
        finder: () => find.text(l10n.ageReviewKeepRefusal),
      ),
      ShownWhen(
        'Allow registration buttons',
        brq: 'BRQ-13 4.2, R11; BRQ-01 A14',
        when: const {
          AdminStaffRole.superAdmin,
          AdminStaffRole.admin,
          AdminStaffRole.moderator,
        },
        finder: () => find.text(l10n.ageReviewAllowRegistration),
      ),
    ];
    for (final role in AdminStaffRole.values) {
      testWidgets('age reviews for ${role.name} in ${locale.languageCode}', (
        tester,
      ) async {
        await pumpModerationScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );
        expectShownWhen(rules, role);
        // Three open reviews, one decided: buttons only on the open ones.
        if (role != AdminStaffRole.support) {
          expect(find.text(l10n.ageReviewKeepRefusal), findsNWidgets(3));
          expect(find.text(l10n.ageReviewAllowRegistration), findsNWidgets(3));
        }
        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
