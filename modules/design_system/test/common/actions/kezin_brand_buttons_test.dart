import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  void noop() {}

  group('KezinAppleButton', () {
    testWidgets('on iOS it is the package button with the given title', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      for (final style in KezinAppleButtonStyle.values) {
        await pumpAction(
          tester,
          KezinAppleButton(onPressed: noop, style: style),
          locale: const Locale('ru'),
        );
        final button = tester.widget<SignInWithAppleButton>(
          find.byType(SignInWithAppleButton),
        );
        expect(button.text, 'Продолжить с Apple');
        expect(button.height, 48);
        expect(button.style, style.system);
        expect(button.borderRadius, KezinShape.radiusFull);
      }
      expect(
        KezinAppleButtonStyle.values.map((style) => style.system),
        [
          SignInWithAppleButtonStyle.whiteOutlined,
          SignInWithAppleButtonStyle.black,
          SignInWithAppleButtonStyle.white,
        ],
      );
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('elsewhere it is drawn from Figma with the logo and title', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinAppleButton(onPressed: noop, title: KezinSignInTitle.signIn),
        locale: const Locale('kk'),
      );
      expect(find.byType(SignInWithAppleButton), findsNothing);
      expect(find.text('Apple арқылы кіру'), findsOneWidget);
      final box = visualSize(tester);
      expect(box, const Size(440, 48));
      final logo = find.byType(SvgPicture);
      expect(tester.getSize(logo).height, 48);
      expect(
        tester.widget<SvgPicture>(logo).colorFilter,
        ColorFilter.mode(schemeOf(tester).shadow, BlendMode.srcIn),
      );
      final title = tester.widget<Text>(find.text('Apple арқылы кіру'));
      expect(title.style?.fontSize, closeTo(48 * 0.43, 0.001));
      final style = frameOf(tester).style;
      expect(style.border?.color, schemeOf(tester).shadow);
      expect(style.background, schemeOf(tester).surfaceContainerLowest);

      // Content is centred in the full width.
      final row = tester.getRect(
        find.ancestor(of: logo, matching: find.byType(Row)).first,
      );
      expect(row.center.dx, closeTo(220, 0.5));
    });

    testWidgets('Black and White styles take the Figma roles', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinAppleButton(
          onPressed: noop,
          style: KezinAppleButtonStyle.black,
        ),
      );
      var style = frameOf(tester).style;
      expect(style.background, schemeOf(tester).shadow);
      expect(style.content, schemeOf(tester).onPrimary);
      expect(style.border, isNull);

      await pumpAction(
        tester,
        KezinAppleButton(
          onPressed: noop,
          style: KezinAppleButtonStyle.white,
        ),
      );
      style = frameOf(tester).style;
      expect(style.background, schemeOf(tester).surfaceContainerLowest);
      expect(style.border, isNull);
    });
  });

  group('KezinGoogleButton', () {
    testWidgets('logo 20, gap 12, padding 16, label/large title', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinGoogleButton(onPressed: noop),
        locale: const Locale('ru'),
      );
      const title = 'Продолжить через Google';
      final logo = tester.getRect(find.byType(SvgPicture));
      final text = tester.getRect(find.text(title));
      expect(logo.size, const Size.square(20));
      expect(text.left - logo.right, 12);
      expect(visualSize(tester), const Size(440, 48));
      final scheme = schemeOf(tester);
      final style = frameOf(tester).style;
      expect(style.background, scheme.surfaceContainerLowest);
      expect(style.border?.color, scheme.outline);
      expect(style.content, scheme.onSurface);
      // The logo keeps its own colors.
      expect(
        tester.widget<SvgPicture>(find.byType(SvgPicture)).colorFilter,
        isNull,
      );
    });

    testWidgets('Neutral and Dark themes take the Figma roles', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinGoogleButton(
          onPressed: noop,
          theme: KezinGoogleButtonTheme.neutral,
          title: KezinSignInTitle.signUp,
        ),
      );
      final scheme = schemeOf(tester);
      var style = frameOf(tester).style;
      expect(style.background, scheme.surfaceContainer);
      expect(style.border, isNull);
      expect(find.text('Sign up with Google'), findsOneWidget);

      await pumpAction(
        tester,
        KezinGoogleButton(
          onPressed: noop,
          theme: KezinGoogleButtonTheme.dark,
        ),
      );
      style = frameOf(tester).style;
      expect(style.background, scheme.inverseSurface);
      expect(style.content, scheme.onInverseSurface);
    });

    testWidgets('hugs at least 140 wide in an unbounded row', (tester) async {
      await pumpAction(
        tester,
        KezinGoogleButton(onPressed: noop),
        layout: (child) => Row(children: [child]),
      );
      final width = visualSize(tester).width;
      expect(width, greaterThanOrEqualTo(140));
      expect(width, lessThan(440));
    });
  });

  group('brand colors stay the light Figma values in the dark theme', () {
    final light = KezinTheme.light().colorScheme;

    testWidgets('Apple, every style', (tester) async {
      final expected = {
        KezinAppleButtonStyle.whiteOutline: (
          light.surfaceContainerLowest,
          light.shadow,
        ),
        KezinAppleButtonStyle.black: (light.shadow, light.onPrimary),
        KezinAppleButtonStyle.white: (
          light.surfaceContainerLowest,
          light.shadow,
        ),
      };
      for (final MapEntry(key: style, value: (background, content))
          in expected.entries) {
        await pumpAction(
          tester,
          KezinAppleButton(onPressed: noop, style: style),
          theme: KezinTheme.dark(),
        );
        expect(schemeOf(tester).brightness, Brightness.dark);
        final paint = frameOf(tester).style;
        expect(paint.background, background, reason: '$style');
        expect(paint.content, content, reason: '$style');
      }
    });

    testWidgets('Google, every theme', (tester) async {
      final expected = {
        KezinGoogleButtonTheme.neutral: (
          light.surfaceContainer,
          light.onSurface,
        ),
        KezinGoogleButtonTheme.light: (
          light.surfaceContainerLowest,
          light.onSurface,
        ),
        KezinGoogleButtonTheme.dark: (
          light.inverseSurface,
          light.onInverseSurface,
        ),
      };
      for (final MapEntry(key: theme, value: (background, content))
          in expected.entries) {
        await pumpAction(
          tester,
          KezinGoogleButton(onPressed: noop, theme: theme),
          theme: KezinTheme.dark(),
        );
        expect(schemeOf(tester).brightness, Brightness.dark);
        final paint = frameOf(tester).style;
        expect(paint.background, background, reason: '$theme');
        expect(paint.content, content, reason: '$theme');
      }
    });
  });
}
