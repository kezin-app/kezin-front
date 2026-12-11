import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

const _user = '00000000-0000-4000-8000-000000000001';
const _event = '10000000-0000-4000-8000-000000000001';

/// Every address of the Web Admin a super admin can open, with seeded data.
const _paths = [
  '/home',
  '/home/moderation',
  '/home/moderation/cases/case-C-2026-0412',
  '/home/moderation/alerts',
  '/home/moderation/stop-words',
  '/home/moderation/age-reviews',
  '/home/users',
  '/home/users/profile/$_user',
  '/home/users/profile/$_user/data-requests',
  '/home/users/deletions',
  '/home/users/staff',
  '/home/events',
  '/home/events/$_event',
  '/home/places',
  '/home/places/new',
  '/home/places/place-4',
  '/home/metrics',
  '/home/metrics/funnel',
  '/home/metrics/users',
  '/home/compliance',
  '/home/compliance/action-log',
  '/home/compliance/access-log',
  '/home/compliance/incidents',
  '/home/compliance/legal-documents',
  '/home/compliance/app-config',
  '/home/compliance/server-config',
];

/// The narrowest window the Web Admin supports (BRQ-13 A15: narrower than
/// 1024 px is the desktop-only screen) and a common laptop window.
const _windows = [Size(1024, 768), Size(1280, 900)];

const _locales = [Locale('en'), Locale('ru'), Locale('kk')];

/// BRQ-13 R12 and A15, project rule 4 (ru / kk / en): every screen lays out
/// in every interface language from 1024 px up. A layout overflow is a
/// Flutter error, so pumping the screen with its seeded data is the check.
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  for (final path in _paths) {
    for (final window in _windows) {
      for (final locale in _locales) {
        testWidgets('$path lays out at ${window.width.toInt()} px in '
            '${locale.languageCode}', (tester) async {
          await harness.pump(
            tester,
            initialPath: path,
            size: window,
            locale: locale,
          );
          await harness.signIn(tester, AdminStaffRole.superAdmin);
          await tester.pump(const Duration(seconds: 1));
          await ShellHarness.settle(tester);

          expect(tester.takeException(), isNull);
          expect(find.byType(AdminNotAvailableState), findsNothing);
        });
      }
    }
  }
}
