import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<BuildContext> _pump(WidgetTester tester, ThemeData theme) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return captured;
}

void main() {
  final modes = <String, (ThemeData, Color, Color)>{
    'light': (
      KezinTheme.light(),
      const Color(0xFF181818),
      const Color(0xFF1D1D1D),
    ),
    'dark': (
      KezinTheme.dark(),
      const Color(0xFFF5F5F5),
      const Color(0xFFE6E6E6),
    ),
  };

  for (final MapEntry(key: mode, value: (theme, primary, onSurface))
      in modes.entries) {
    testWidgets('accessors read the $mode Kezin theme', (tester) async {
      final context = await _pump(tester, theme);

      expect(context.kezinColors.primary, primary);
      final brand = mode == 'light'
          ? KezinBrandColors.light
          : KezinBrandColors.dark;
      expect(context.kezinBrand, brand);
      expect(context.kezinText.bodyLarge?.fontSize, 16);
      expect(context.kezinText.bodyLarge?.color, onSurface);
      expect(context.kezinTextEmphasized.bodyLarge.fontWeight, FontWeight.w500);
      expect(context.kezinTextEmphasized.bodyLarge.color, onSurface);
      expect(
        context.kezinElevations.focusIndicator,
        BorderSide(color: primary, width: 2),
      );
      expect(
        context.kezinElevations.focusIndicator.strokeAlign,
        BorderSide.strokeAlignInside,
      );
    });
  }

  testWidgets('kezinAssets exposes the country flags', (tester) async {
    final context = await _pump(tester, KezinTheme.light());

    expect(
      context.kezinAssets.icons.countryFlags.kazakhstan.path,
      'assets/icons/country_flags/kazakhstan.png',
    );
    expect(context.kezinAssets.icons.countryFlags.values, hasLength(4));
  });

  testWidgets('a missing extension throws a StateError naming it', (
    tester,
  ) async {
    final context = await _pump(tester, ThemeData());

    expect(
      () => context.kezinBrand,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('KezinBrandColors'),
        ),
      ),
    );
    expect(
      () => context.kezinTextEmphasized,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('KezinEmphasizedTextTheme'),
        ),
      ),
    );
    expect(
      () => context.kezinElevations,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('KezinElevations'),
        ),
      ),
    );
    expect(context.kezinColors, isA<ColorScheme>());
    expect(context.kezinText, isA<TextTheme>());
  });
}
