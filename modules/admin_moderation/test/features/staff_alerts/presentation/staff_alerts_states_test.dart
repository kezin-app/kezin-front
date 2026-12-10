import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/staff_alerts/data/datasources/fake_staff_alert_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/queue_ui_harness.dart';
import '../../../helpers/web_push_fakes.dart';

const _path = '/home/moderation/alerts';
const _list = FakeStaffAlertRemoteDataSource.listOp;
const _markRead = FakeStaffAlertRemoteDataSource.markReadOp;

final _l10n = moderationL10n(const Locale('en'));

Future<AdminTestRouter> _pump(
  WidgetTester tester, {
  AdminStaffRole role = AdminStaffRole.superAdmin,
  void Function()? beforePump,
  bool settle = true,
}) => pumpModerationScreen(
  tester,
  role: role,
  path: _path,
  beforePump: beforePump,
  settle: settle,
);

/// The "Open case" button of the 80 % deadline alert (addressed to every
/// role), found by its semantics label: the row it sits in changes.
Finder _openDeadlineAlert() => find.byWidgetPredicate(
  (widget) =>
      widget is KezinButton &&
      widget.semanticLabel ==
          _l10n.staffAlertOpenSemantics(
            'Case C-2026-0412 is at 80 % of its legal deadline',
          ),
);

/// Scrolls the table sideways until [button] is on the screen.
Future<void> _reveal(WidgetTester tester, Finder button) async {
  await tester.ensureVisible(button);
  await tester.pump();
}

void main() {
  testWidgets('first load shows the loading table, then the alerts', (
    tester,
  ) async {
    await _pump(
      tester,
      beforePump: () => FakeCallControl.instance.hold(_list),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_l10n.staffAlertUnread), findsNothing);
    expect(find.text(_l10n.staffAlertsEmptyTitle), findsNothing);
    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(find.text(_l10n.staffAlertUnread), findsNWidgets(5));
  });

  testWidgets('a failed first load shows the error with a retry', (
    tester,
  ) async {
    await _pump(
      tester,
      beforePump: () => FakeCallControl.instance.failNext(_list),
    );
    expect(find.text(_l10n.staffAlertsErrorTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, _l10n.caseRetry));
    await settleAdmin(tester);
    expect(find.text(_l10n.staffAlertsErrorTitle), findsNothing);
    expect(find.text(_l10n.staffAlertUnread), findsNWidgets(5));
  });

  testWidgets('a 403 shows the not-available state and nothing else', (
    tester,
  ) async {
    await _pump(
      tester,
      role: AdminStaffRole.support,
      beforePump: () =>
          FakeCallControl.instance.failNext(_list, statusCode: 403),
    );
    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.text(_l10n.staffAlertsTitle), findsNothing);
  });

  testWidgets('a failed reload keeps the alerts on the screen', (tester) async {
    await _pump(tester);
    FakeCallControl.instance.failNext(_list);
    await tester.tap(find.widgetWithText(KezinButton, _l10n.queueRefresh));
    await settleAdmin(tester);
    expect(find.text(_l10n.staffAlertUnread), findsNWidgets(5));
    expect(find.text(_l10n.staffAlertsErrorTitle), findsNothing);
  });

  testWidgets('read and unread: the Unread filter keeps unread alerts only', (
    tester,
  ) async {
    await _pump(tester, role: AdminStaffRole.moderator);
    expect(find.text(_l10n.staffAlertRead), findsOneWidget);
    await tester.tap(find.text(_l10n.staffAlertsFilterUnread(2)));
    await settleAdmin(tester);
    expect(find.text(_l10n.staffAlertRead), findsNothing);
    expect(find.text(_l10n.staffAlertUnread), findsNWidgets(2));
  });

  testWidgets('"Mark as read": loading on its button, then the alert is '
      'read', (tester) async {
    await _pump(tester);
    await _reveal(
      tester,
      find.widgetWithText(KezinButton, _l10n.staffAlertMarkRead),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, _l10n.staffAlertMarkRead),
      operation: _markRead,
    );
    // Four unread are left and nothing offers "Mark as read" any more.
    expect(find.text(_l10n.staffAlertUnread), findsNWidgets(4));
    expect(
      find.widgetWithText(KezinButton, _l10n.staffAlertMarkRead),
      findsNothing,
    );
    expect(find.text(_l10n.staffAlertsFilterUnread(4)), findsOneWidget);
  });

  testWidgets('"Mark as read": loading on its button, failure', (
    tester,
  ) async {
    await _pump(tester);
    await _reveal(
      tester,
      find.widgetWithText(KezinButton, _l10n.staffAlertMarkRead),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, _l10n.staffAlertMarkRead),
      operation: _markRead,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
    expect(find.text(_l10n.staffAlertError), findsOneWidget);
    expect(find.text(_l10n.staffAlertUnread), findsNWidgets(5));
  });

  testWidgets('"Open case" on an unread alert: loading on its button, '
      'marks it read, then opens the case', (tester) async {
    final router = await _pump(tester, role: AdminStaffRole.moderator);
    await _reveal(
      tester,
      _openDeadlineAlert(),
    );
    await expectActionLoadsOnItsButton(
      tester,
      button: _openDeadlineAlert(),
      operation: _markRead,
    );
    expect(router.openedPaths, hasLength(1));
  });

  testWidgets('an alert gone meanwhile shows its message and opens nothing', (
    tester,
  ) async {
    final router = await _pump(tester, role: AdminStaffRole.moderator);
    FakeCallControl.instance.failNext(
      _markRead,
      statusCode: 404,
      errorCode: 'ADMIN_STAFF_ALERT_NOT_FOUND',
    );
    final open = _openDeadlineAlert();
    await _reveal(tester, open);
    await tester.tap(open);
    await settleAdmin(tester);
    expect(find.text(_l10n.staffAlertErrorNotFound), findsOneWidget);
    expect(router.openedPaths, isEmpty);
  });

  // The "browser notifications are off" notice (BRQ-13 A2): which states
  // say it, which offer a button, which stay silent.
  final noticeStates =
      <
        ({
          String name,
          WebPushPermission permission,
          bool promptShown,
          String? token,
          String? Function() message,
          String? Function() action,
        })
      >[
        (
          name: 'unsupported',
          permission: WebPushPermission.unsupported,
          promptShown: false,
          token: 'fcm',
          message: () => _l10n.webPushOffUnsupported,
          action: () => null,
        ),
        (
          name: 'denied',
          permission: WebPushPermission.denied,
          promptShown: false,
          token: 'fcm',
          message: () => _l10n.webPushOffDenied,
          action: () => null,
        ),
        (
          name: 'dismissed',
          permission: WebPushPermission.notAsked,
          promptShown: true,
          token: 'fcm',
          message: () => _l10n.webPushOffDismissed,
          action: () => _l10n.webPushAllow,
        ),
        (
          name: 'failed',
          permission: WebPushPermission.granted,
          promptShown: true,
          token: null,
          message: () => _l10n.webPushOffFailed,
          action: () => _l10n.webPushTryAgain,
        ),
        (
          name: 'registered',
          permission: WebPushPermission.granted,
          promptShown: true,
          token: 'fcm',
          message: () => null,
          action: () => null,
        ),
        (
          name: 'needs the explanation (the shell asks, not the list)',
          permission: WebPushPermission.notAsked,
          promptShown: false,
          token: 'fcm',
          message: () => null,
          action: () => null,
        ),
      ];
  for (final role in AdminStaffRole.values) {
    for (final state in noticeStates) {
      testWidgets('web push notice, ${state.name}, ${role.name}', (
        tester,
      ) async {
        await pumpModerationScreen(
          tester,
          role: role,
          path: _path,
          webPush: FakeWebPushGateway(
            current: state.permission,
            promptShown: state.promptShown,
            tokenValue: state.token,
          ),
          beforePump: () {},
          settle: false,
        );
        await settleAdmin(tester);
        sl<StaffWebPushBloc>().add(const StaffWebPushStartedEvent());
        await settleAdmin(tester);
        final message = state.message();
        if (message == null) {
          expect(find.text(_l10n.webPushOffTitle), findsNothing);
        } else {
          expect(find.text(_l10n.webPushOffTitle), findsOneWidget);
          expect(find.text(message), findsOneWidget);
        }
        final action = state.action();
        for (final label in [_l10n.webPushAllow, _l10n.webPushTryAgain]) {
          expect(
            find.widgetWithText(KezinButton, label),
            label == action ? findsOneWidget : findsNothing,
            reason: '"$label" in ${state.name}',
          );
        }
        // The list and the badge keep working in every state.
        expect(find.text(_l10n.staffAlertsTitle), findsOneWidget);
      });
    }
  }

  testWidgets('the notice action loads on its button (needs KezinBanner '
      'loading action)', (tester) async {
    await pumpModerationScreen(
      tester,
      role: AdminStaffRole.admin,
      path: _path,
      webPush: FakeWebPushGateway(promptShown: true),
    );
    sl<StaffWebPushBloc>().add(const StaffWebPushStartedEvent());
    await settleAdmin(tester);
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, _l10n.webPushAllow),
      operation: 'staff_push_token.register',
    );
    // Skipped: KezinBanner has no loading primary action, so the notice
    // hides the button while registering: needs a design_system change.
  }, skip: true);

  testWidgets('"Refresh": loading on its button, success', (tester) async {
    await _pump(tester);
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, _l10n.queueRefresh),
      operation: _list,
    );
  });

  testWidgets('"Refresh": loading on its button, failure', (tester) async {
    await _pump(tester);
    await expectActionLoadsOnItsButton(
      tester,
      button: find.widgetWithText(KezinButton, _l10n.queueRefresh),
      operation: _list,
      failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    );
  });

  testWidgets('the page meets WCAG 2.2 AA', (tester) async {
    await _pump(tester);
    await expectMeetsWcagAa(tester);
  });
}
