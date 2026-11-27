import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar_account_menu.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

const _destinations = [
  KezinNavigationDestination(
    label: 'Dashboard',
    icon: KezinIcons.feedOutline,
    selectedIcon: KezinIcons.feedFilled,
  ),
  KezinNavigationDestination(
    label: 'Users',
    icon: KezinIcons.person,
    selectedIcon: KezinIcons.person,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(1440, 900),
}) async {
  tester.view.physicalSize = size;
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
    var logouts = 0;

    SidebarAccountMenu menu({String? email, bool compact = false}) =>
        SidebarAccountMenu(
          compact: compact,
          userEmail: email,
          onLogout: () => logouts++,
        );

    Widget host(SidebarAccountMenu child) => SizedBox(
      width: 264,
      child: Align(alignment: Alignment.bottomCenter, child: child),
    );

    setUp(() => logouts = 0);

    testWidgets('label: e-mail, else "Account"', (tester) async {
      await _pump(tester, host(menu(email: 'a@k.kz')));
      expect(find.text('a@k.kz'), findsOneWidget);
      await _pump(tester, host(menu(email: '  ')));
      expect(find.text('Account'), findsOneWidget);
      await _pump(tester, host(menu()));
      expect(find.text('Account'), findsOneWidget);
    });

    testWidgets('compact shows the icon without text', (tester) async {
      await _pump(tester, host(menu(email: 'a@k.kz', compact: true)));
      expect(find.text('a@k.kz'), findsNothing);
      expect(find.byType(KezinNavigationItem), findsOneWidget);
    });

    testWidgets('the menu is titled with the e-mail and has log out only', (
      tester,
    ) async {
      await _pump(tester, host(menu(email: 'a@k.kz')));
      await tester.tap(find.byType(KezinNavigationItem));
      await tester.pumpAndSettle();
      final shown = tester.widget<KezinMenu>(find.byType(KezinMenu));
      expect(shown.title, 'a@k.kz');
      expect(shown.items, hasLength(1));
      final logout = shown.items.single;
      expect(logout.label, 'Log out');
      expect(logout.destructive, isTrue);
      expect(logout.separated, isTrue);
      expect(logout.icon, isNotNull);

      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(logouts, 1);
    });
  });

  group('Sidebar', () {
    Sidebar sidebar({
      bool? collapsed,
      ValueChanged<bool>? onCollapsedChanged,
    }) => Sidebar(
      destinations: _destinations,
      selectedIndex: 1,
      onSelected: (_) {},
      collapsed: collapsed,
      onCollapsedChanged: onCollapsedChanged ?? (_) {},
      onLogout: () {},
      userEmail: 'a@k.kz',
    );

    testWidgets('brand, admin sections, selected section, account row', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, sidebar());
      expect(find.text('Kezin Admin'), findsOneWidget);
      final kezin = tester.widget<KezinSidebar>(find.byType(KezinSidebar));
      expect(kezin.semanticLabel, 'Admin sections');
      expect(kezin.selectedIndex, 1);
      expect(find.byType(SidebarAccountMenu), findsOneWidget);
      handle.dispose();
    });

    testWidgets('toggle 264 ↔ 88; the footer follows compact', (
      tester,
    ) async {
      final changes = <bool>[];
      await _pump(tester, sidebar(onCollapsedChanged: changes.add));
      expect(tester.getSize(find.byType(KezinSidebar)).width, 264);
      expect(
        tester
            .widget<SidebarAccountMenu>(find.byType(SidebarAccountMenu))
            .compact,
        isFalse,
      );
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
      expect(find.text('a@k.kz'), findsNothing);
    });
  });
}
