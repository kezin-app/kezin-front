import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_app/src/shell/admin_sidebar.dart';
import 'package:admin_app/src/shell/sidebar_account_menu.dart';
import 'package:brand/brand_config.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';

const _staff = AdminCurrentStaff(
  userId: 'staff-1',
  email: 'a@k.kz',
  displayName: 'Aigul',
  role: AdminStaffRole.moderator,
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: KezinTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
        AdminAppLocalizations.delegate,
      ],
      supportedLocales: AdminAppLocalizations.supportedLocales,
      home: Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            child,
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    ),
  );
}

void main() {
  usePackageAssets();

  group('SidebarAccountMenu', () {
    var signOuts = 0;

    Widget host(SidebarAccountMenu child) => SizedBox(
      width: 264,
      child: Align(alignment: Alignment.bottomCenter, child: child),
    );

    SidebarAccountMenu menu({AdminCurrentStaff? staff, bool compact = false}) =>
        SidebarAccountMenu(
          compact: compact,
          staff: staff,
          onSignOut: () => signOuts++,
        );

    setUp(() => signOuts = 0);

    testWidgets('label: the name, else "Account"', (tester) async {
      await _pump(tester, host(menu(staff: _staff)));
      expect(find.text('Aigul'), findsOneWidget);
      await _pump(tester, host(menu()));
      expect(find.text('Account'), findsOneWidget);
    });

    testWidgets('compact shows the icon without text', (tester) async {
      await _pump(tester, host(menu(staff: _staff, compact: true)));
      expect(find.text('Aigul'), findsNothing);
      expect(find.byType(KezinNavigationItem), findsOneWidget);
    });

    testWidgets('the popover shows the identity and Sign out', (tester) async {
      await _pump(tester, host(menu(staff: _staff)));
      await tester.tap(find.byType(KezinNavigationItem));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(KezinAccountMenu), findsOneWidget);
      expect(find.textContaining('a@k.kz'), findsOneWidget);
      expect(find.textContaining('Moderator'), findsOneWidget);

      await tester.tap(find.text('Sign out'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(signOuts, 1);
      expect(find.byType(KezinAccountMenu), findsNothing);
    });
  });

  group('AdminSidebar', () {
    AdminSidebar sidebar({
      bool? collapsed,
      ValueChanged<bool>? onCollapsedChanged,
      AdminSectionBadges? badges,
      ValueChanged<AdminSection>? onSelected,
    }) => AdminSidebar(
      sections: AdminSection.forRole(AdminStaffRole.support),
      selected: AdminSection.users,
      badges: badges ?? AdminSectionBadges(),
      onSectionSelected: onSelected ?? (_) {},
      collapsed: collapsed,
      onCollapsedChanged: onCollapsedChanged ?? (_) {},
      onSignOut: () {},
      staff: _staff,
    );

    testWidgets('brand, the role sections, selected section, account row', (
      tester,
    ) async {
      await _pump(tester, sidebar());
      expect(find.text('${BrandConfig.appName} Admin'), findsOneWidget);
      final shown = tester.widget<KezinSidebar>(find.byType(KezinSidebar));
      expect(shown.destinations, hasLength(5));
      expect(shown.selectedIndex, 1);
      expect(shown.landmark, isFalse);
      expect(find.byType(SidebarAccountMenu), findsOneWidget);
    });

    testWidgets('selecting an item reports its section', (tester) async {
      final selected = <AdminSection>[];
      await _pump(tester, sidebar(onSelected: selected.add));

      await tester.tap(find.text('Places'));

      expect(selected, [AdminSection.places]);
    });

    testWidgets('a badge shows while a count is provided', (tester) async {
      final badges = AdminSectionBadges();
      await _pump(tester, sidebar(badges: badges));
      expect(find.byType(KezinBadge), findsNothing);

      badges.setCount(AdminSection.moderation, 5);
      await tester.pump();

      expect(find.byType(KezinBadge), findsOneWidget);
    });

    testWidgets('toggle 264 and 88; the footer follows compact', (
      tester,
    ) async {
      final changes = <bool>[];
      await _pump(tester, sidebar(onCollapsedChanged: changes.add));
      expect(tester.getSize(find.byType(KezinSidebar)).width, 264);
      await tester.tap(find.bySemanticsLabel('Collapse menu'));
      expect(changes, [true]);
      await _pump(tester, sidebar(collapsed: true));
      expect(tester.getSize(find.byType(KezinSidebar)).width, 88);
      expect(
        tester
            .widget<SidebarAccountMenu>(find.byType(SidebarAccountMenu))
            .compact,
        isTrue,
      );
    });
  });
}
