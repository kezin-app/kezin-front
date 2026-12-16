import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

void main() {
  usePackageAssets();

  final header = find.byType(KezinMobileHeader);
  final theme = KezinTheme.light();

  Future<void> pumpHeader(
    WidgetTester tester,
    KezinMobileHeader child, {
    Size size = const Size(440, 900),
    EdgeInsets padding = EdgeInsets.zero,
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: size,
    padding: padding,
    textScale: textScale,
    child: Align(alignment: Alignment.topCenter, child: child),
  );

  testWidgets('logo and city: padding 16, Surface, Figma styles', (
    tester,
  ) async {
    await pumpHeader(tester, const KezinMobileHeader(city: 'Алматы'));
    expect(tester.getSize(header), const Size(440, 68));
    final logo = tester.widget<Text>(find.text(brandWordmark));
    expect(logo.style?.fontSize, theme.textTheme.headlineMedium?.fontSize);
    expect(logo.style?.color, theme.colorScheme.onSurface);
    expect(tester.getTopLeft(find.text(brandWordmark)), const Offset(16, 16));
    final city = tester.widget<Text>(find.text('Алматы'));
    expect(city.style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
    expect(tester.getTopRight(find.text('Алматы')).dx, 440 - 16);
    final pin = tester.widget<KezinIcon>(find.byType(KezinIcon));
    expect(pin.icon, KezinIcons.mapPin);
    expect(pin.size, 20);
    final fill = tester.widget<ColoredBox>(
      find.descendant(of: header, matching: find.byType(ColoredBox)).first,
    );
    expect(fill.color, theme.colorScheme.surface);
  });

  testWidgets('greeting fills, city button, actions after the city', (
    tester,
  ) async {
    var cityTaps = 0;
    final handle = tester.ensureSemantics();
    await pumpHeader(
      tester,
      KezinMobileHeader(
        showLogo: false,
        greeting: 'Добрый вечер, Баха',
        city: 'Алматы',
        onCityPressed: () => cityTaps++,
        actions: [
          KezinIconButton(
            icon: KezinIcons.search,
            semanticLabel: 'Поиск',
            type: KezinButtonType.text,
            onPressed: () {},
          ),
        ],
      ),
    );
    expect(find.text(brandWordmark), findsNothing);
    final greeting = tester.widget<Text>(find.text('Добрый вечер, Баха'));
    expect(
      greeting.style?.fontWeight,
      theme.extension<KezinEmphasizedTextTheme>()?.titleLarge.fontWeight,
    );
    expect(
      tester.getTopLeft(find.byType(KezinIconButton)).dx,
      greaterThan(tester.getTopRight(find.text('Алматы')).dx),
    );
    await tester.tap(find.text('Алматы'));
    expect(cityTaps, 1);
    expect(
      tester.getSemantics(find.text('Алматы')),
      isSemantics(
        label: 'Алматы',
        hint: 'Choose city',
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
        isFocusable: true,
      ),
    );
    expect(
      find.ancestor(
        of: find.text('Алматы'),
        matching: find.byType(KezinPressable),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('wordmark is a header; top safe area inside the Surface', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpHeader(
      tester,
      const KezinMobileHeader(city: 'Алматы'),
      padding: const EdgeInsets.only(top: 47),
    );
    expect(tester.getSize(header).height, 68 + 47);
    expect(tester.getTopLeft(find.text(brandWordmark)).dy, 47 + 16);
    expect(
      tester.getSemantics(find.text(brandWordmark)),
      isSemantics(label: brandWordmark, isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('unbounded width: the Figma 440', (tester) async {
    await pumpShell(
      tester,
      child: const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: KezinMobileHeader(city: 'Алматы'),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(header).width, 440);
  });

  testWidgets('320 wide, text scale 2: no overflow', (tester) async {
    await pumpHeader(
      tester,
      const KezinMobileHeader(
        greeting: 'Добрый вечер, Бахытжан Ерланович',
        city: 'Алматы',
      ),
      size: const Size(320, 700),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
