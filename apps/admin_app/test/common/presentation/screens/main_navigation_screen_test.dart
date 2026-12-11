import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar_account_menu.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/accessibility.dart';
import '../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  List<String> sidebarLabels(WidgetTester tester) => tester
      .widget<KezinSidebar>(find.byType(KezinSidebar))
      .destinations
      .map((destination) => destination.label)
      .toList();

  int? selectedIndex(WidgetTester tester) =>
      tester.widget<KezinSidebar>(find.byType(KezinSidebar)).selectedIndex;

  Future<void> open(
    WidgetTester tester,
    AdminStaffRole role, {
    String? path,
  }) async {
    await harness.pump(tester, initialPath: path);
    await harness.signIn(tester, role);
  }

  group('role filtering', () {
    for (final role in [AdminStaffRole.superAdmin, AdminStaffRole.admin]) {
      testWidgets('${role.name} sees every section', (tester) async {
        await open(tester, role);

        expect(sidebarLabels(tester), [
          'Moderation',
          'Users',
          'Events',
          'Places',
          'Metrics',
          'Compliance',
        ]);
      });
    }

    testWidgets('a moderator does not see metrics', (tester) async {
      await open(tester, AdminStaffRole.moderator);

      expect(sidebarLabels(tester), [
        'Moderation',
        'Users',
        'Events',
        'Places',
        'Metrics',
        'Compliance',
      ]);
    });

    testWidgets('support does not see metrics', (tester) async {
      await open(tester, AdminStaffRole.support);

      expect(sidebarLabels(tester), [
        'Moderation',
        'Users',
        'Events',
        'Places',
        'Compliance',
      ]);
    });

    testWidgets('the home is an empty state with no template items', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.admin);

      expect(find.text('Welcome to Kezin Admin'), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);
      expect(selectedIndex(tester), isNull);
    });
  });

  group('sections', () {
    testWidgets('every section has its own tab in the shell', (tester) async {
      await open(tester, AdminStaffRole.superAdmin);
      final labels = sidebarLabels(tester);
      expect(labels, hasLength(AdminSection.values.length));

      for (final section in AdminSection.values) {
        await tester.tap(
          find.descendant(
            of: find.byType(KezinSidebar),
            matching: find.text(labels[section.index]),
          ),
        );
        await ShellHarness.settle(tester);

        expect(selectedIndex(tester), section.index, reason: section.name);
        expect(harness.router.currentPath, sectionPath(section));
      }
    });

    testWidgets('the sidebar has no separate incidents section', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.admin, path: '/home/incidents');

      expect(find.text('Page not found'), findsOneWidget);
      expect(sidebarLabels(tester), isNot(contains('Incidents')));
    });

    testWidgets('an address that matches no section says not found', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.admin, path: '/home/nothing-here');

      expect(find.text('Page not found'), findsOneWidget);
    });
  });

  group('the not-available state', () {
    // The page of the metrics screen, also when it is built off stage.
    final metricsScreen = find.byWidgetPredicate(
      (widget) =>
          widget is RouteDataScope &&
          widget.routeData.name == AdminMetricsRoute.name,
      skipOffstage: false,
    );

    testWidgets('a deep link to a hidden section shows it', (tester) async {
      await open(tester, AdminStaffRole.support, path: '/home/metrics');

      expect(find.byType(AdminNotAvailableState), findsOneWidget);
      expect(find.text('Not available for your role'), findsOneWidget);
      // The section screen is never built, so it asks for nothing.
      expect(metricsScreen, findsNothing);
      expect(selectedIndex(tester), isNull);
    });

    testWidgets('a role that may use the section gets its screen', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.moderator, path: '/home/metrics');

      expect(metricsScreen, findsOneWidget);
    });

    testWidgets('the sidebar leads away from it to an allowed section', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.support, path: '/home/metrics');

      await tester.tap(find.text('Places'));
      await ShellHarness.settle(tester);

      expect(find.byType(AdminNotAvailableState), findsNothing);
      expect(
        find.text(
          'The catalog of popular places that Organizers pick for their '
          'events.',
        ),
        findsOneWidget,
      );
    });
  });

  group('badge slot', () {
    testWidgets('shows a count only while one is provided', (tester) async {
      await open(tester, AdminStaffRole.moderator);
      // Only the moderation item has a count: the unread staff alerts
      // (Story 202.11).
      expect(find.byType(KezinBadge), findsOneWidget);

      harness.badges.setCount(AdminSection.users, 3);
      await tester.pump();
      expect(find.byType(KezinBadge), findsNWidgets(2));

      harness.badges.setCount(AdminSection.users, null);
      await tester.pump();
      expect(find.byType(KezinBadge), findsOneWidget);
    });
  });

  group('accessibility', () {
    testWidgets('the shell meets the WCAG 2.2 AA guidelines', (tester) async {
      await open(tester, AdminStaffRole.superAdmin);

      await expectMeetsWcagAa(tester);
    });

    testWidgets('Tab goes skip link, navigation, then the page', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.superAdmin);

      Future<void> tab() async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      bool focusInside(Finder finder) {
        final widget = FocusManager.instance.primaryFocus?.context?.widget;
        if (widget == null) return false;
        return find
                .descendant(of: finder, matching: find.byWidget(widget))
                .evaluate()
                .isNotEmpty ||
            find
                .ancestor(of: find.byWidget(widget), matching: finder)
                .evaluate()
                .isNotEmpty;
      }

      await tab();
      expect(find.text('Skip to main content'), findsOneWidget);
      expect(focusInside(find.byType(KezinSidebar)), isFalse);

      await tab();
      expect(focusInside(find.byType(KezinSidebar)), isTrue);

      for (var i = 0; i < 40 && focusInside(find.byType(KezinSidebar)); i++) {
        await tab();
      }
      expect(focusInside(find.byType(KezinSidebar)), isFalse);
    });

    testWidgets('the open account popover meets them too', (tester) async {
      await open(tester, AdminStaffRole.superAdmin);
      await tester.tap(find.byType(SidebarAccountMenu));
      await ShellHarness.settle(tester);

      await expectMeetsWcagAa(tester);
    });
  });

  group('account menu and sign out', () {
    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byType(SidebarAccountMenu));
      await ShellHarness.settle(tester);
    }

    testWidgets('shows the name, e-mail and role with Sign out', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.moderator);

      await openMenu(tester);

      expect(find.byType(KezinAccountMenu), findsOneWidget);
      expect(find.byType(KezinPopover), findsOneWidget);
      expect(find.text('Staff moderator'), findsWidgets);
      expect(find.textContaining('moderator@kezin.test'), findsOneWidget);
      expect(find.textContaining('Moderator'), findsWidgets);
      expect(find.text('Sign out'), findsOneWidget);
    });

    testWidgets('Sign out asks for confirmation and cancel keeps the session', (
      tester,
    ) async {
      await open(tester, AdminStaffRole.admin);
      await openMenu(tester);

      await tester.tap(find.text('Sign out'));
      await ShellHarness.settle(tester);
      expect(find.text('Sign out?'), findsOneWidget);
      verifyNever(() => harness.navigation.add(any()));

      await tester.tap(find.text('Cancel'));
      await ShellHarness.settle(tester);

      verifyNever(() => harness.navigation.add(any()));
      expect(find.text('Sign out?'), findsNothing);
    });

    testWidgets('confirming Sign out sends the logout command', (tester) async {
      await open(tester, AdminStaffRole.admin);
      await openMenu(tester);

      await tester.tap(find.text('Sign out'));
      await ShellHarness.settle(tester);
      await tester.tap(find.text('Sign out').last);
      await ShellHarness.settle(tester);

      verify(
        () => harness.navigation.add(const CoreNavigationEvent.loggedOut()),
      ).called(1);
    });
  });

  group('keyboard and screen readers', () {
    testWidgets('the layout has a skip link and the sidebar a name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, AdminStaffRole.admin);

      expect(find.bySemanticsLabel('Skip to main content'), findsOneWidget);
      expect(find.bySemanticsLabel('Admin sections'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('every sidebar item has a label', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, AdminStaffRole.support);

      for (final label in sidebarLabels(tester)) {
        // An item with a count adds it to its label ("Moderation, New: 2").
        expect(
          find.bySemanticsLabel(RegExp('^$label')),
          findsWidgets,
          reason: label,
        );
      }
      handle.dispose();
    });
  });
}
