import 'package:brand/brand.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

KezinAccountMenu _signedIn({
  VoidCallback? onProfile,
  VoidCallback? onSignOut,
}) => KezinAccountMenu.signedIn(
  name: 'Баха Есентай',
  detail: '+7 707 123 45 67',
  items: [
    KezinAccountMenuItem(label: 'Мой профиль', onTap: onProfile ?? () {}),
    KezinAccountMenuItem(label: 'Мои встречи', onTap: () {}),
    KezinAccountMenuItem(label: 'Сохранённое', onTap: () {}),
    KezinAccountMenuItem(label: 'Уведомления', count: 3, onTap: () {}),
    KezinAccountMenuItem(label: 'Настройки', onTap: () {}),
    KezinAccountMenuItem(label: 'Поддержка', onTap: () {}),
  ],
  signOutLabel: 'Выйти',
  onSignOut: onSignOut ?? () {},
);

KezinAccountMenu _signedOut({VoidCallback? onSignIn}) =>
    KezinAccountMenu.signedOut(
      title: 'Присоединяйтесь к ${BrandConfig.appName}',
      body: 'Войдите, чтобы создавать встречи и находить компанию.',
      signInLabel: 'Войти',
      onSignIn: onSignIn ?? () {},
    );

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final menu = find.byType(KezinAccountMenu);

  testWidgets('signed in: identity, rows with badge, destructive sign-out', (
    tester,
  ) async {
    var profile = 0;
    var signOut = 0;
    await pumpProduct(
      tester,
      _signedIn(onProfile: () => profile++, onSignOut: () => signOut++),
      width: 320,
    );
    final avatar = tester.widget<KezinAvatar>(find.byType(KezinAvatar));
    expect(avatar.size, KezinAvatarSize.large);
    expect(avatar.name, 'Баха Есентай');
    expect(
      tester.widget<Text>(find.text('Баха Есентай')).style?.fontSize,
      theme.textTheme.titleMedium?.fontSize,
    );
    expect(find.byType(KezinSettingsRow), findsNWidgets(6));
    expect(find.byType(KezinDivider), findsNWidgets(2));
    expect(find.byType(KezinBadge), findsOneWidget);
    final button = tester.widget<KezinButton>(find.byType(KezinButton));
    expect(button.type, KezinButtonType.text);
    expect(button.tone, KezinActionTone.destructive);
    await tester.tap(find.text('Мой профиль'));
    await tester.tap(find.text('Выйти'));
    expect((profile, signOut), (1, 1));
    // Content only: padding 8 (the popover or sheet gives the surface).
    expect(
      tester.getTopLeft(find.byType(KezinAvatar)) - tester.getTopLeft(menu),
      const Offset(8, 8),
    );
  });

  testWidgets('signed out: header, body and the sign-in button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var signIn = 0;
    await pumpProduct(tester, _signedOut(onSignIn: () => signIn++));
    expect(find.byType(KezinAvatar), findsNothing);
    expect(
      tester.getSemantics(
        find.text('Присоединяйтесь к ${BrandConfig.appName}'),
      ),
      isSemantics(isHeader: true),
    );
    await tester.tap(find.text('Войти'));
    expect(signIn, 1);
    handle.dispose();
  });

  testWidgets('no rows: one divider; count 0 shows no badge', (tester) async {
    await pumpProduct(
      tester,
      KezinAccountMenu.signedIn(
        name: 'Баха Есентай',
        items: const [],
        signOutLabel: 'Выйти',
        onSignOut: () {},
      ),
    );
    expect(find.byType(KezinDivider), findsOneWidget);
    await pumpProduct(
      tester,
      KezinAccountMenu.signedIn(
        name: 'Баха Есентай',
        items: [
          KezinAccountMenuItem(label: 'Уведомления', count: 0, onTap: () {}),
        ],
        signOutLabel: 'Выйти',
        onSignOut: () {},
      ),
    );
    expect(find.byType(KezinBadge), findsNothing);
  });

  test('names and labels must not be empty', () {
    expect(
      () => KezinAccountMenu.signedIn(
        name: '',
        items: const [],
        signOutLabel: 'Выйти',
        onSignOut: () {},
      ),
      throwsAssertionError,
    );
    expect(
      () => KezinAccountMenu.signedOut(
        title: BrandConfig.appName,
        signInLabel: '',
        onSignIn: () {},
      ),
      throwsAssertionError,
    );
  });

  testWidgets('unbounded 320; RTL; 320 × 2 Kazakh fits', (tester) async {
    await pumpProduct(tester, _signedIn(), width: null);
    expect(tester.getSize(menu).width, KezinSize.popoverMaxWidth);
    await pumpProduct(tester, _signedIn(), direction: TextDirection.rtl);
    expect(
      tester.getTopRight(menu).dx -
          tester.getTopRight(find.byType(KezinAvatar)).dx,
      8,
    );
    await pumpProduct(
      tester,
      KezinAccountMenu.signedIn(
        name: 'Бақберді Есентай',
        detail: '+7 707 123 45 67',
        items: [
          KezinAccountMenuItem(label: 'Менің профилім', onTap: () {}),
          KezinAccountMenuItem(
            label: 'Хабарландырулар',
            count: 120,
            onTap: () {},
          ),
        ],
        signOutLabel: 'Шығу',
        onSignOut: () {},
      ),
      width: 320,
      textScale: 2,
      locale: const Locale('kk'),
    );
    expect(tester.takeException(), isNull);
  });

  productGoldens(
    'account_menu',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [_signedIn(), _signedOut()],
    ),
    width: 320,
  );
}
