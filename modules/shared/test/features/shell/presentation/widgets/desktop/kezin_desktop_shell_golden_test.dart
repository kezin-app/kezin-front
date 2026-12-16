import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _destinations = [
  KezinNavigationDestination(
    label: 'Лента',
    icon: KezinIcons.feedOutline,
    selectedIcon: KezinIcons.feedFilled,
  ),
  KezinNavigationDestination(
    label: 'Мои встречи',
    icon: KezinIcons.plansOutline,
    selectedIcon: KezinIcons.plansFilled,
  ),
  KezinNavigationDestination(
    label: 'Уведомления',
    icon: KezinIcons.bell,
    selectedIcon: KezinIcons.bell,
  ),
  KezinNavigationDestination(
    label: 'Профиль',
    icon: KezinIcons.profileOutline,
    selectedIcon: KezinIcons.profileFilled,
  ),
];

/// `KezinDesktopHeader` (signed in, guest) and `KezinDesktopFooter`, light
/// and dark (deferred-work L194, L203). The images are generated and
/// compared on Linux only (see `flutter_test_config.dart`).
void main() {
  usePackageAssets();

  final languages = [
    for (final language in ['Русский', 'Қазақша', 'English'])
      KezinMenuItem(
        label: language,
        selected: language == 'Русский',
        onSelected: () {},
      ),
  ];

  final signedIn = KezinDesktopHeader(
    destinations: _destinations,
    selectedIndex: 0,
    onSelected: (_) {},
    createLabel: 'Создать',
    onCreate: () {},
    languageLabel: 'RU',
    languages: languages,
  );
  final guest = KezinDesktopHeader(
    destinations: _destinations.take(3).toList(),
    selectedIndex: 0,
    onSelected: (_) {},
    createLabel: 'Создать',
    onCreate: () {},
    languageLabel: 'RU',
    languages: languages,
    signInLabel: 'Войти',
    onSignIn: () {},
  );
  final footer = KezinDesktopFooter(
    tagline: 'Less scrolling. More living.',
    links: [
      for (final label in ['О проекте', 'Правила сообщества', 'Поддержка'])
        KezinFooterLink(label: label, onPressed: () {}),
    ],
    copyright: '© 2026 ${BrandConfig.appName} · Алматы',
  );

  final cases = [
    ('desktop_header_signed_in', signedIn),
    ('desktop_header_guest', guest),
    ('desktop_footer', footer),
  ];

  group('desktop shell goldens', () {
    for (final (name, widget) in cases) {
      for (final dark in [false, true]) {
        final theme = dark ? 'dark' : 'light';

        testWidgets('$name, $theme', (tester) async {
          await pumpProduct(tester, widget, width: 1280, dark: dark);
          await expectProductGolden(tester, '${name}_$theme');
        });
      }
    }
  });
}
