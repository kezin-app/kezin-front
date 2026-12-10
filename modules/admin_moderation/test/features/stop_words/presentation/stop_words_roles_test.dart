import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/queue_ui_harness.dart';

const _path = '/home/moderation/stop-words';

void main() {
  for (final locale in queueUiLocales) {
    final l10n = moderationL10n(locale);
    // BRQ-04 S5, R11 and A15 (stop words); BRQ-13 4.2: Support reads only,
    // the roles that work cases (moderator, admin, super admin) add, edit
    // and remove (decision of 202.12).
    const editors = {
      AdminStaffRole.superAdmin,
      AdminStaffRole.admin,
      AdminStaffRole.moderator,
    };
    final rules = <ShownWhen<AdminStaffRole>>[
      ShownWhen(
        'the stop word table with its title',
        brq: 'BRQ-04 S5; BRQ-13 4.2',
        when: AdminStaffRole.values.toSet(),
        finder: () => find.text(l10n.stopWordsTitle),
      ),
      ShownWhen(
        'the Add a term button',
        brq: 'BRQ-04 S5 step 1, R11; BRQ-13 4.2',
        when: editors,
        finder: () => find.widgetWithText(KezinButton, l10n.stopWordsAdd),
      ),
      ShownWhen(
        'the Actions column',
        brq: 'BRQ-04 R11; BRQ-13 4.2',
        when: editors,
        finder: () => find.text(l10n.stopWordsColumnActions),
      ),
      ShownWhen(
        'Edit buttons',
        brq: 'BRQ-04 S5, R11; BRQ-13 4.2',
        when: editors,
        finder: () => find.widgetWithText(KezinButton, l10n.stopWordEdit),
      ),
      ShownWhen(
        'Remove buttons',
        brq: 'BRQ-04 S5, R11; BRQ-13 4.2',
        when: editors,
        finder: () => find.widgetWithText(KezinButton, l10n.stopWordRemove),
      ),
    ];
    for (final role in AdminStaffRole.values) {
      testWidgets('stop words for ${role.name} in ${locale.languageCode}', (
        tester,
      ) async {
        await pumpModerationScreen(
          tester,
          role: role,
          path: _path,
          locale: locale,
        );
        expectShownWhen(rules, role);
        // Eight seeded terms, a row each with both buttons for an editor.
        if (editors.contains(role)) {
          expect(
            find.widgetWithText(KezinButton, l10n.stopWordEdit),
            findsNWidgets(8),
          );
          expect(
            find.widgetWithText(KezinButton, l10n.stopWordRemove),
            findsNWidgets(8),
          );
        }
        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
