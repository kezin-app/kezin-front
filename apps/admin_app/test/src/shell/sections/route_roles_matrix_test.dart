import 'package:admin_test_support/admin_test_support.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

const _all = {
  AdminStaffRole.superAdmin,
  AdminStaffRole.admin,
  AdminStaffRole.moderator,
  AdminStaffRole.support,
};
const _admins = {AdminStaffRole.superAdmin, AdminStaffRole.admin};
const _actors = {
  AdminStaffRole.superAdmin,
  AdminStaffRole.admin,
  AdminStaffRole.moderator,
};

const _user = '00000000-0000-4000-8000-000000000001';

/// Who may open which address of the Web Admin. An address a role may not
/// use shows "Not available for your role" in place of the content, also
/// when it is opened by its URL. One row per address, with the requirement
/// it comes from (BRQ-13 or a recorded decision of
/// `admin-autonomous-decisions.md`).
final _routes = <ShownWhen<AdminStaffRole>>[
  _route(
    '/home/moderation',
    'BRQ-13 4.2: every role reads complaints; 202-1',
    _all,
  ),
  _route(
    '/home/moderation/cases/case-C-2026-0412',
    'BRQ-13 4.2: Support reads complaints; 202-2',
    _all,
  ),
  _route('/home/moderation/alerts', 'BRQ-13 A2; 202-11', _all),
  _route(
    '/home/moderation/stop-words',
    'BRQ-04 R11; 202-12: Support reads',
    _all,
  ),
  _route(
    '/home/moderation/age-reviews',
    'BRQ-13 A7; 202-9: Support reads',
    _all,
  ),
  _route('/home/users', 'BRQ-13 4.2, S3: Support reads profiles', _all),
  _route('/home/users/profile/$_user', 'BRQ-13 4.2, S3 step 2', _all),
  _route(
    '/home/users/profile/$_user/data-requests',
    'BRQ-13 4.2, S3 step 3; 203-3: not for a moderator',
    {AdminStaffRole.superAdmin, AdminStaffRole.admin, AdminStaffRole.support},
  ),
  _route(
    '/home/users/deletions',
    'BRQ-13 S3 step 3, AC9; 203-4',
    {AdminStaffRole.superAdmin, AdminStaffRole.admin, AdminStaffRole.support},
  ),
  _route(
    '/home/users/staff',
    'BRQ-13 4.2: only Admin manages staff; 203-6: super admin',
    {AdminStaffRole.superAdmin},
  ),
  _route('/home/events', 'BRQ-13 S7; 204-1', _all),
  _route('/home/places', 'BRQ-13 S6; 205-1: Support reads', _all),
  _route(
    '/home/metrics',
    'BRQ-13 S8 step 1: Admin or Moderator; Q-ADMIN-SUPPORT-1',
    _actors,
  ),
  _route('/home/metrics/funnel', 'BRQ-14; 206-4, 206-1', _actors),
  _route(
    '/home/metrics/users',
    'BRQ-13 S4: Admin exports the counter; 206-3',
    _admins,
  ),
  _route('/home/compliance', 'BRQ-13 R6, R7; 207-1', _all),
  _route(
    '/home/compliance/action-log',
    'BRQ-13 R6; 207-1: not for Support',
    _actors,
  ),
  _route(
    '/home/compliance/access-log',
    'BRQ-13 R7: Admin only; 207-1',
    _admins,
  ),
  _route(
    '/home/compliance/incidents',
    'BRQ-13 S5: Admin registers incidents; 208-1',
    _admins,
  ),
  _route(
    '/home/compliance/legal-documents',
    '207-x: every role reads the versions',
    _all,
  ),
  _route(
    '/home/compliance/app-config',
    '207-x: every role reads the configuration',
    _all,
  ),
  _route(
    '/home/compliance/server-config',
    '207-x: every role reads the configuration',
    _all,
  ),
];

/// A row says for which roles the address shows its content, so the finder
/// is "no not-available state".
ShownWhen<AdminStaffRole> _route(
  String path,
  String brq,
  Set<AdminStaffRole> roles,
) => ShownWhen<AdminStaffRole>(
  path,
  brq: brq,
  when: roles,
  finder: () => find.byType(AdminNotAvailableState),
);

void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  for (final route in _routes) {
    for (final role in AdminStaffRole.values) {
      final allowed = route.when.contains(role);
      testWidgets('${role.name} opening ${route.what} by its URL sees '
          '${allowed ? 'the screen' : 'the not-available state'} '
          '(${route.brq})', (tester) async {
        await harness.pump(
          tester,
          initialPath: route.what,
          locale: const Locale('ru'),
        );
        await harness.signIn(tester, role);
        await tester.pump(const Duration(seconds: 1));
        await ShellHarness.settle(tester);

        expect(
          route.finder(),
          allowed ? findsNothing : findsOneWidget,
          reason:
              '${route.what} is ${allowed ? '' : 'not '}for ${role.name} '
              '(${route.brq})',
        );
      });
    }
  }
}
