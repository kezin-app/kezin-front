import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_case_registration_remote_data_source.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/queue_ui_harness.dart';

const _register = FakeCaseRegistrationRemoteDataSource.registerOp;
const _userId = '22222222-2222-2222-2222-222222222222';
final _path = AdminModerationPaths.userActionOf(_userId);

final _l10n = moderationL10n(const Locale('en'));

void main() {
  // BRQ-13 S3 step 2, 4.2 (Support applies no action), Q12, D-21: opening
  // the action step registers a staff case on the user and moves to it;
  // Support is refused without a request.
  for (final role in AdminStaffRole.values) {
    for (final locale in queueUiLocales) {
      testWidgets(
        'user action for ${role.name} in ${locale.languageCode}',
        (tester) async {
          final l10n = moderationL10n(locale);
          await pumpModerationScreen(
            tester,
            role: role,
            path: _path,
            locale: locale,
          );
          final calls = FakeCallControl.instance.calls(_register);
          if (role == AdminStaffRole.support) {
            expect(calls, 0, reason: 'Support sends no request');
            expect(find.text(l10n.registerCaseErrorTitle), findsOneWidget);
            expect(find.text(l10n.registerCaseErrorForbidden), findsOneWidget);
          } else {
            expect(calls, 1);
            expect(find.text(l10n.registerCaseErrorTitle), findsNothing);
            // The case it opened on loads its own data.
            await settleAdmin(tester);
            await settleAdmin(tester);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('while the case is registered the screen shows its progress', (
    tester,
  ) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.moderator,
      path: _path,
      beforePump: () => FakeCallControl.instance.hold(_register),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(findProgressWidgets(), findsWidgets);
    FakeCallControl.instance.release(_register);
    await settleAdmin(tester);
    expect(find.text(_l10n.registerCaseErrorTitle), findsNothing);
    await settleAdmin(tester);
    await settleAdmin(tester);
  });

  testWidgets('a failed registration shows the error and a retry that sends '
      'the request again', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      beforePump: () => FakeCallControl.instance.failNext(_register),
    );
    expect(find.text(_l10n.registerCaseErrorTitle), findsOneWidget);
    expect(find.text(_l10n.caseRetry), findsOneWidget);
    await tester.tap(find.text(_l10n.caseRetry));
    await settleAdmin(tester);
    expect(FakeCallControl.instance.calls(_register), 2);
    expect(find.text(_l10n.registerCaseErrorTitle), findsNothing);
    await settleAdmin(tester);
    await settleAdmin(tester);
  });
}
