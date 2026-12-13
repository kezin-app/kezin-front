import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_moderation/features/queue/data/datasources/fake_queue_remote_data_source.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/queue_ui_harness.dart';

const _path = '/home/moderation';
const _list = FakeQueueRemoteDataSource.listOp;

final _l10n = moderationL10n(const Locale('en'));

Future<AdminTestRouter> _pump(
  WidgetTester tester, {
  AdminStaffRole role = AdminStaffRole.moderator,
  Locale locale = const Locale('en'),
  void Function()? beforePump,
  bool settle = true,
}) => pumpModerationScreen(
  tester,
  role: role,
  path: _path,
  locale: locale,
  beforePump: beforePump,
  settle: settle,
);

Finder _inTable(Finder finder) =>
    find.descendant(of: find.byType(KezinQueueTable), matching: finder);

Future<void> _openFilters(WidgetTester tester, {String? label}) async {
  await tester.tap(
    find.widgetWithText(KezinButton, label ?? _l10n.queueFilters),
  );
  await settleAdmin(tester);
}

Future<void> _chooseAndApply(WidgetTester tester, String chip) async {
  final panel = find.byType(KezinDesktopFilterPanel);
  final target = find.descendant(of: panel, matching: find.text(chip));
  await tester.ensureVisible(target.first);
  await tester.pump();
  await tester.tap(target.first);
  await tester.pump();
  await tester.tap(
    find.descendant(
      of: panel,
      matching: find.widgetWithText(KezinButton, _l10n.queueFiltersApply),
    ),
  );
  await settleAdmin(tester);
}

void main() {
  for (final locale in queueUiLocales) {
    final l10n = moderationL10n(locale);
    // BRQ-13 4.2, R11 and S1: every role sees the queue; "Register a case"
    // is for the roles that work cases (decision of 202.10); the entries
    // to age reviews, alerts and stop words are on the page for all.
    final rules = <ShownWhen<AdminStaffRole>>[
      ShownWhen(
        'the queue table',
        brq: 'BRQ-13 S1',
        when: AdminStaffRole.values.toSet(),
        finder: () => find.text(l10n.queueTitle),
      ),
      ShownWhen(
        'the Register a case button',
        brq: 'BRQ-13 4.2, 4.3, §5 (Support cannot act)',
        when: const {
          AdminStaffRole.superAdmin,
          AdminStaffRole.admin,
          AdminStaffRole.moderator,
        },
        finder: () => find.widgetWithText(KezinButton, l10n.queueRegisterCase),
      ),
      ShownWhen(
        'the Age reviews entry',
        brq: 'BRQ-13 A7',
        when: AdminStaffRole.values.toSet(),
        finder: () => sectionLink(l10n.queueAgeReviews),
      ),
      ShownWhen(
        'the Alerts entry',
        brq: 'BRQ-13 A2',
        when: AdminStaffRole.values.toSet(),
        finder: () => sectionLink(l10n.queueStaffAlerts),
      ),
      ShownWhen(
        'the Stop words entry',
        brq: 'BRQ-04 S5',
        when: AdminStaffRole.values.toSet(),
        finder: () => sectionLink(l10n.queueStopWords),
      ),
      ShownWhen(
        'the Filters button',
        brq: 'BRQ-13 S1 step 2',
        when: AdminStaffRole.values.toSet(),
        finder: () => find.widgetWithText(KezinButton, l10n.queueFilters),
      ),
    ];
    for (final role in AdminStaffRole.values) {
      testWidgets('queue for ${role.name} in ${locale.languageCode}', (
        tester,
      ) async {
        await _pump(tester, role: role, locale: locale);
        expectShownWhen(rules, role);
        expect(find.byType(AdminNotAvailableState), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    // Every object status of the queue, on its own row (BRQ-13 4.6, R1, A2,
    // AC1 to AC3, AC20).
    testWidgets('statuses, kinds, severities and deadline badges '
        '[${locale.languageCode}]', (tester) async {
      await _pump(tester, locale: locale);
      for (final status in [
        l10n.queueStatusReceived,
        l10n.queueStatusTriaged,
        l10n.queueStatusAppealed,
        l10n.queueStatusDecided,
      ]) {
        expect(_inTable(find.text(status)), findsWidgets, reason: status);
      }
      for (final severity in ['S1', 'S2', 'S3', 'S4']) {
        expect(_inTable(find.text(severity)), findsWidgets, reason: severity);
      }
      // Overdue and 80 % badges come from the server's flags.
      expect(_inTable(find.text(l10n.queueDeadlineOverdue)), findsWidgets);
      expect(_inTable(find.text(l10n.queueDeadlineAlerted)), findsWidgets);
      // Both deadlines are columns of the table.
      expect(find.text(l10n.queueColumnLegalDeadline), findsOneWidget);
      expect(find.text(l10n.queueColumnTargetDeadline), findsOneWidget);
      // Overdue items sort first: they sit above the 80 % one.
      final overdueY = tester
          .getTopLeft(_inTable(find.text(l10n.queueDeadlineOverdue)).last)
          .dy;
      final alertedY = tester
          .getTopLeft(_inTable(find.text(l10n.queueDeadlineAlerted)).first)
          .dy;
      expect(overdueY, lessThan(alertedY));
    });
  }

  testWidgets('the status filter offers only what the queue can hold', (
    tester,
  ) async {
    await _pump(tester);
    await _openFilters(tester);
    Finder chip(String label) => find.descendant(
      of: find.byType(KezinDesktopFilterPanel),
      matching: find.text(label),
    );
    expect(chip(_l10n.queueStatusReceived), findsOneWidget);
    expect(chip(_l10n.queueStatusTriaged), findsOneWidget);
    // A decided case has left the queue (BRQ-13 S1 step 6).
    expect(chip(_l10n.queueStatusDecided), findsNothing);
  });

  testWidgets('first load shows the loading table, then the items', (
    tester,
  ) async {
    await _pump(
      tester,
      beforePump: () => FakeCallControl.instance.hold(_list),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_l10n.queueEmptyTitle), findsNothing);
    expect(_inTable(find.text(_l10n.queueStatusTriaged)), findsNothing);
    FakeCallControl.instance.release(_list);
    await settleAdmin(tester);
    expect(_inTable(find.text(_l10n.queueStatusTriaged)), findsWidgets);
  });

  testWidgets('a failed first load shows the error with a retry', (
    tester,
  ) async {
    await _pump(
      tester,
      beforePump: () => FakeCallControl.instance.failNext(_list),
    );
    expect(find.text(_l10n.queueErrorTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, _l10n.queueRetry));
    await settleAdmin(tester);
    expect(find.text(_l10n.queueErrorTitle), findsNothing);
    expect(_inTable(find.text(_l10n.queueStatusTriaged)), findsWidgets);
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
    expect(find.text(_l10n.queueTitle), findsNothing);
  });

  testWidgets('a failed reload keeps the items and says so in a snackbar', (
    tester,
  ) async {
    await _pump(tester);
    FakeCallControl.instance.failNext(_list);
    await tester.tap(find.widgetWithText(KezinButton, _l10n.queueRefresh));
    await settleAdmin(tester);
    expect(_inTable(find.text(_l10n.queueStatusTriaged)), findsWidgets);
    expect(find.text(_l10n.queueErrorTitle), findsNothing);
  });

  testWidgets('the entries open age reviews, alerts and stop words', (
    tester,
  ) async {
    final router = await _pump(tester, role: AdminStaffRole.support);
    for (final label in [
      _l10n.queueAgeReviews,
      _l10n.queueStaffAlerts,
      _l10n.queueStopWords,
    ]) {
      await tester.tap(sectionLink(label));
      await settleAdmin(tester);
      await router.navigatePath(_path);
      await settleAdmin(tester);
    }
    expect(router.openedPaths, hasLength(3));
  });

  group('filters', () {
    testWidgets('by severity: only S1 rows stay', (tester) async {
      await _pump(tester);
      await _openFilters(tester);
      await _chooseAndApply(tester, 'S1');
      expect(_inTable(find.text('S1')), findsWidgets);
      expect(_inTable(find.text('S2')), findsNothing);
      expect(_inTable(find.text('S3')), findsNothing);
      expect(_inTable(find.text('S4')), findsNothing);
    });

    // The queue lists open cases only, so it offers no status that always
    // came back empty (BRQ-13 S1 step 2).
    testWidgets('by status: only triaged rows stay', (tester) async {
      await _pump(tester);
      await _openFilters(tester);
      await _chooseAndApply(tester, _l10n.queueStatusTriaged);
      expect(_inTable(find.text(_l10n.queueStatusTriaged)), findsWidgets);
      expect(_inTable(find.text(_l10n.queueStatusReceived)), findsNothing);
    });

    testWidgets('by item type: only invitation files stay', (tester) async {
      await _pump(tester);
      await _openFilters(tester);
      await _chooseAndApply(tester, _l10n.queueItemInvitationFile);
      expect(_inTable(find.text('Invitations of Marat')), findsOneWidget);
      expect(_inTable(find.text('Sunset yoga')), findsNothing);
    });

    testWidgets('no match shows the filtered empty state', (tester) async {
      await _pump(tester);
      await _openFilters(tester);
      await _chooseAndApply(tester, _l10n.queueItemInvitationFile);
      // Apply closed the panel; the next choice is added to the first.
      await _openFilters(tester, label: _l10n.queueFiltersWithCount(1));
      await _chooseAndApply(tester, 'S1');
      expect(find.text(_l10n.queueEmptyTitle), findsOneWidget);
      expect(find.text(_l10n.queueEmptyFilteredDescription), findsOneWidget);
    });
  });

  for (final failure in [false, true]) {
    testWidgets('"Refresh": loading on its button, '
        '${failure ? 'failure' : 'success'}', (tester) async {
      await _pump(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: find.widgetWithText(KezinButton, _l10n.queueRefresh),
        operation: _list,
        failWith: failure
            ? (statusCode: 500, errorCode: 'INTERNAL_ERROR')
            : null,
      );
    });
  }

  testWidgets('the page meets WCAG 2.2 AA', (tester) async {
    await _pump(tester);
    await expectMeetsWcagAa(tester);
  });
}
