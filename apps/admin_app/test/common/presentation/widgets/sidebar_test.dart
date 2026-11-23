import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar.dart';
import 'package:admin_app/src/common/presentation/widgets/sidebar_account_menu.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

class _MockConfig extends Mock implements CoreAppConfig {}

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
    final calls = <String>[];

    SidebarAccountMenu menu({
      String? name,
      String? email,
      bool compact = false,
    }) => SidebarAccountMenu(
      compact: compact,
      baseUrl: 'https://example.test',
      userFullName: name,
      userEmail: email,
      onLogout: () => calls.add('logout'),
      onEditProfileTapped: () => calls.add('edit'),
      onNotificationsTapped: () => calls.add('notifications'),
      onPreferencesTapped: () => calls.add('preferences'),
      onDevicesTapped: () => calls.add('devices'),
    );

    Widget host(SidebarAccountMenu child) => SizedBox(
      width: 264,
      child: Align(alignment: Alignment.bottomCenter, child: child),
    );

    setUp(calls.clear);

    testWidgets('label: name, else e-mail, else "Account"; avatar', (
      tester,
    ) async {
      await _pump(tester, host(menu(name: 'Aida N.', email: 'a@k.kz')));
      expect(find.text('Aida N.'), findsOneWidget);
      expect(find.byType(KezinAvatar), findsOneWidget);
      await _pump(tester, host(menu(email: 'a@k.kz')));
      expect(find.text('a@k.kz'), findsOneWidget);
      await _pump(tester, host(menu()));
      expect(find.text('Account'), findsOneWidget);
    });

    testWidgets('compact shows the avatar without text', (tester) async {
      await _pump(tester, host(menu(name: 'Aida N.', compact: true)));
      expect(find.text('Aida N.'), findsNothing);
      expect(find.byType(KezinAvatar), findsOneWidget);
    });

    testWidgets('opens the menu; each item calls its callback', (
      tester,
    ) async {
      const items = {
        'Edit profile': 'edit',
        'Notifications and sounds': 'notifications',
        'Preferences': 'preferences',
        'Devices': 'devices',
        'Log out': 'logout',
      };
      for (final MapEntry(key: label, value: call) in items.entries) {
        await _pump(tester, host(menu(name: 'Aida N.', email: 'a@k.kz')));
        await tester.tap(find.byType(KezinNavigationItem));
        await tester.pumpAndSettle();
        expect(find.text('Aida N. · a@k.kz'), findsOneWidget);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(calls.last, call, reason: label);
      }
      expect(calls, items.values.toList());
    });

    testWidgets('log out is destructive and separated', (tester) async {
      await _pump(tester, host(menu(name: 'Aida N.')));
      await tester.tap(find.byType(KezinNavigationItem));
      await tester.pumpAndSettle();
      final shown = tester.widget<KezinMenu>(find.byType(KezinMenu));
      final logout = shown.items.last;
      expect(logout.label, 'Log out');
      expect(logout.destructive, isTrue);
      expect(logout.separated, isTrue);
      expect(shown.items.every((item) => item.icon != null), isTrue);
    });
  });

  group('Sidebar', () {
    setUp(() {
      final config = _MockConfig();
      when(() => config.baseUrl).thenReturn('https://example.test');
      GetIt.instance.registerSingleton<CoreAppConfig>(config);
    });
    tearDown(() => GetIt.instance.reset());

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
      onEditProfileTapped: () {},
      onNotificationsTapped: () {},
      onPreferencesTapped: () {},
      onDevicesTapped: () {},
      userFullName: 'Aida N.',
      userEmail: 'a@k.kz',
    );

    testWidgets('brand, admin name, selected section, account row', (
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
      expect(find.text('Aida N.'), findsNothing);
    });
  });
}
