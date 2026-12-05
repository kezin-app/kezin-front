import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/expected_tokens.dart';

Map<String, Color> _paletteColors(KezinPalette palette) => {
  'primary': palette.primary,
  'onPrimary': palette.onPrimary,
  'primaryContainer': palette.primaryContainer,
  'onPrimaryContainer': palette.onPrimaryContainer,
  'secondary': palette.secondary,
  'onSecondary': palette.onSecondary,
  'secondaryContainer': palette.secondaryContainer,
  'onSecondaryContainer': palette.onSecondaryContainer,
  'tertiary': palette.tertiary,
  'onTertiary': palette.onTertiary,
  'tertiaryContainer': palette.tertiaryContainer,
  'onTertiaryContainer': palette.onTertiaryContainer,
  'error': palette.error,
  'onError': palette.onError,
  'errorContainer': palette.errorContainer,
  'onErrorContainer': palette.onErrorContainer,
  'background': palette.background,
  'onBackground': palette.onBackground,
  'surface': palette.surface,
  'onSurface': palette.onSurface,
  'surfaceVariant': palette.surfaceVariant,
  'onSurfaceVariant': palette.onSurfaceVariant,
  'outline': palette.outline,
  'outlineVariant': palette.outlineVariant,
  'inverseSurface': palette.inverseSurface,
  'inverseOnSurface': palette.inverseOnSurface,
  'inversePrimary': palette.inversePrimary,
  'surfaceTint': palette.surfaceTint,
  'shadow': palette.shadow,
  'scrim': palette.scrim,
  'surfaceDim': palette.surfaceDim,
  'surfaceBright': palette.surfaceBright,
  'surfaceContainerLowest': palette.surfaceContainerLowest,
  'surfaceContainerLow': palette.surfaceContainerLow,
  'surfaceContainer': palette.surfaceContainer,
  'surfaceContainerHigh': palette.surfaceContainerHigh,
  'surfaceContainerHighest': palette.surfaceContainerHighest,
  'primaryFixed': palette.primaryFixed,
  'primaryFixedDim': palette.primaryFixedDim,
  'onPrimaryFixed': palette.onPrimaryFixed,
  'onPrimaryFixedVariant': palette.onPrimaryFixedVariant,
  'secondaryFixed': palette.secondaryFixed,
  'secondaryFixedDim': palette.secondaryFixedDim,
  'onSecondaryFixed': palette.onSecondaryFixed,
  'onSecondaryFixedVariant': palette.onSecondaryFixedVariant,
  'tertiaryFixed': palette.tertiaryFixed,
  'tertiaryFixedDim': palette.tertiaryFixedDim,
  'onTertiaryFixed': palette.onTertiaryFixed,
  'onTertiaryFixedVariant': palette.onTertiaryFixedVariant,
  'brand': palette.brand,
  'onBrand': palette.onBrand,
};

const _baseStyles = <String, TextStyle>{
  'displayLarge': KezinTypeScale.displayLarge,
  'displayMedium': KezinTypeScale.displayMedium,
  'displaySmall': KezinTypeScale.displaySmall,
  'headlineLarge': KezinTypeScale.headlineLarge,
  'headlineMedium': KezinTypeScale.headlineMedium,
  'headlineSmall': KezinTypeScale.headlineSmall,
  'titleLarge': KezinTypeScale.titleLarge,
  'titleMedium': KezinTypeScale.titleMedium,
  'titleSmall': KezinTypeScale.titleSmall,
  'bodyLarge': KezinTypeScale.bodyLarge,
  'bodyMedium': KezinTypeScale.bodyMedium,
  'bodySmall': KezinTypeScale.bodySmall,
  'labelLarge': KezinTypeScale.labelLarge,
  'labelMedium': KezinTypeScale.labelMedium,
  'labelSmall': KezinTypeScale.labelSmall,
};

const _emphasizedStyles = <String, TextStyle>{
  'displayLarge': KezinTypeScale.displayLargeEmphasized,
  'displayMedium': KezinTypeScale.displayMediumEmphasized,
  'displaySmall': KezinTypeScale.displaySmallEmphasized,
  'headlineLarge': KezinTypeScale.headlineLargeEmphasized,
  'headlineMedium': KezinTypeScale.headlineMediumEmphasized,
  'headlineSmall': KezinTypeScale.headlineSmallEmphasized,
  'titleLarge': KezinTypeScale.titleLargeEmphasized,
  'titleMedium': KezinTypeScale.titleMediumEmphasized,
  'titleSmall': KezinTypeScale.titleSmallEmphasized,
  'bodyLarge': KezinTypeScale.bodyLargeEmphasized,
  'bodyMedium': KezinTypeScale.bodyMediumEmphasized,
  'bodySmall': KezinTypeScale.bodySmallEmphasized,
  'labelLarge': KezinTypeScale.labelLargeEmphasized,
  'labelMedium': KezinTypeScale.labelMediumEmphasized,
  'labelSmall': KezinTypeScale.labelSmallEmphasized,
};

void main() {
  group('KezinPalette', () {
    test('light holds every Figma Schemes value', () {
      expect(
        _paletteColors(KezinPalette.light),
        expectedLightColors.map((name, hex) => MapEntry(name, Color(hex))),
      );
    });

    test('dark holds every Figma Schemes value', () {
      expect(
        _paletteColors(KezinPalette.dark),
        expectedDarkColors.map((name, hex) => MapEntry(name, Color(hex))),
      );
    });
  });

  test('KezinSpacing matches the Figma spacing collection', () {
    expect(KezinSpacing.values, [0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64]);
    expect(
      [
        KezinSpacing.spacing0,
        KezinSpacing.spacing2,
        KezinSpacing.spacing4,
        KezinSpacing.spacing8,
        KezinSpacing.spacing12,
        KezinSpacing.spacing16,
        KezinSpacing.spacing20,
        KezinSpacing.spacing24,
        KezinSpacing.spacing32,
        KezinSpacing.spacing40,
        KezinSpacing.spacing48,
        KezinSpacing.spacing64,
      ],
      [0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64],
    );
  });

  group('KezinShape', () {
    test('corner sizes match Figma', () {
      expect(
        [
          KezinShape.none,
          KezinShape.extraSmall,
          KezinShape.small,
          KezinShape.medium,
          KezinShape.large,
          KezinShape.largeIncreased,
          KezinShape.extraLarge,
          KezinShape.extraLargeIncreased,
          KezinShape.extraExtraLarge,
          KezinShape.full,
        ],
        [0, 4, 8, 12, 16, 20, 28, 32, 48, 1000],
      );
    });

    test('radii and borders carry the same corner sizes', () {
      expect(KezinShape.radiusNone, BorderRadius.zero);
      expect(KezinShape.radiusExtraSmall, BorderRadius.circular(4));
      expect(KezinShape.radiusSmall, BorderRadius.circular(8));
      expect(KezinShape.radiusMedium, BorderRadius.circular(12));
      expect(KezinShape.radiusLarge, BorderRadius.circular(16));
      expect(KezinShape.radiusLargeIncreased, BorderRadius.circular(20));
      expect(KezinShape.radiusExtraLarge, BorderRadius.circular(28));
      expect(KezinShape.radiusExtraLargeIncreased, BorderRadius.circular(32));
      expect(KezinShape.radiusExtraExtraLarge, BorderRadius.circular(48));
      expect(KezinShape.radiusFull, BorderRadius.circular(1000));
      expect(
        KezinShape.radiusExtraLargeTop,
        const BorderRadius.vertical(top: Radius.circular(28)),
      );

      expect(KezinShape.shapeNone.borderRadius, BorderRadius.zero);
      expect(
        KezinShape.shapeExtraSmall.borderRadius,
        BorderRadius.circular(4),
      );
      expect(KezinShape.shapeSmall.borderRadius, BorderRadius.circular(8));
      expect(KezinShape.shapeMedium.borderRadius, BorderRadius.circular(12));
      expect(KezinShape.shapeLarge.borderRadius, BorderRadius.circular(16));
      expect(
        KezinShape.shapeLargeIncreased.borderRadius,
        BorderRadius.circular(20),
      );
      expect(
        KezinShape.shapeExtraLarge.borderRadius,
        BorderRadius.circular(28),
      );
      expect(
        KezinShape.shapeExtraLargeIncreased.borderRadius,
        BorderRadius.circular(32),
      );
      expect(
        KezinShape.shapeExtraExtraLarge.borderRadius,
        BorderRadius.circular(48),
      );
      expect(
        KezinShape.shapeExtraLargeTop.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(28)),
      );
      expect(KezinShape.shapeFull, const StadiumBorder());
    });
  });

  test('KezinSize matches the base Figma component sizes', () {
    expect(<String, double>{
      'textFieldMedium': KezinSize.textFieldMedium,
      'chip': KezinSize.chip,
      'appBarCompact': KezinSize.appBarCompact,
      'snackbar': KezinSize.snackbar,
      'navigationIndicatorWidth': KezinSize.navigationIndicatorWidth,
      'navigationIndicatorHeight': KezinSize.navigationIndicatorHeight,
      'navigationRail': KezinSize.navigationRail,
      'dragHandleWidth': KezinSize.dragHandleWidth,
      'dragHandleHeight': KezinSize.dragHandleHeight,
      'progressLinear': KezinSize.progressLinear,
      'tableHeaderRow': KezinSize.tableHeaderRow,
      'tableRow': KezinSize.tableRow,
      'strokeDefault': KezinSize.strokeDefault,
      'strokeEmphasized': KezinSize.strokeEmphasized,
      'buttonMinWidth': KezinSize.buttonMinWidth,
      'fab': KezinSize.fab,
      'brandButtonMinWidth': KezinSize.brandButtonMinWidth,
      'googleLogo': KezinSize.googleLogo,
      'iconSmall': KezinSize.iconSmall,
      'progressCircular': KezinSize.progressCircular,
      'progressCircularStroke': KezinSize.progressCircularStroke,
      'textFieldCompact': KezinSize.textFieldCompact,
      'textAreaMin': KezinSize.textAreaMin,
      'fieldMinWidth': KezinSize.fieldMinWidth,
      'fieldMaxWidth': KezinSize.fieldMaxWidth,
      'fieldDefaultWidth': KezinSize.fieldDefaultWidth,
      'numberFieldTextMinWidth': KezinSize.numberFieldTextMinWidth,
      'numberFieldValueMinWidth': KezinSize.numberFieldValueMinWidth,
      'otpCell': KezinSize.otpCell,
    }, expectedComponentSizes);
  });

  test('KezinElevation Material levels match their expected values', () {
    expect(<String, double>{
      'materialLevel0': KezinElevation.materialLevel0,
      'materialLevel1': KezinElevation.materialLevel1,
      'materialLevel3': KezinElevation.materialLevel3,
    }, expectedMaterialLevels);
  });

  test('KezinSize matches the Figma size rules', () {
    expect(KezinSize.touchTargetMobile, 48);
    expect(KezinSize.touchTargetWeb, 24);
    expect(
      [KezinSize.buttonSmall, KezinSize.buttonMedium, KezinSize.buttonLarge],
      [40, 48, 64],
    );
    expect(
      [KezinSize.listItem56, KezinSize.listItem72, KezinSize.listItem88],
      [56, 72, 88],
    );
    expect(
      [
        KezinSize.avatar32,
        KezinSize.avatar40,
        KezinSize.avatar56,
        KezinSize.avatar80,
      ],
      [32, 40, 56, 80],
    );
    expect(KezinSize.icon, 24);
    expect(KezinSize.referenceWidthMobile, 440);
    expect(KezinSize.referenceWidthDesktop, 1440);
  });

  group('KezinTypeScale', () {
    test('has 15 base and 15 emphasized styles', () {
      expect(_baseStyles.keys, expectedTextStyles.keys);
      expect(_emphasizedStyles.keys, expectedTextStyles.keys);
    });

    for (final MapEntry(key: name, value: expected)
        in expectedTextStyles.entries) {
      test('$name matches Figma, base and emphasized', () {
        expect(
          describeTextStyle(_baseStyles[name]),
          describeExpectedTextStyle(expected, expected.weight),
        );
        expect(
          describeTextStyle(_emphasizedStyles[name]),
          describeExpectedTextStyle(expected, expected.emphasizedWeight),
        );
        expect(_baseStyles[name]?.color, isNull);
        expect(_emphasizedStyles[name]?.color, isNull);
      });
    }
  });

  test('KezinState matches the Figma state opacities', () {
    expect(KezinState.hover, 0.08);
    expect(KezinState.focus, 0.10);
    expect(KezinState.pressed, 0.10);
    expect(KezinState.dragged, 0.16);
    expect(KezinState.disabledContent, 0.38);
    expect(KezinState.disabledContainer, 0.12);
    expect(KezinState.overlayScrim, 0.32);
  });

  test('KezinMotion matches the Figma durations and easings', () {
    expect(KezinMotion.durationShort, const Duration(milliseconds: 100));
    expect(KezinMotion.durationMedium, const Duration(milliseconds: 300));
    expect(KezinMotion.durationLong, const Duration(milliseconds: 500));
    expect(KezinMotion.durationEnter, const Duration(milliseconds: 300));
    expect(KezinMotion.durationExit, const Duration(milliseconds: 200));
    expect(KezinMotion.durationHover, const Duration(milliseconds: 100));
    expect(KezinMotion.durationPressed, const Duration(milliseconds: 100));
    expect(KezinMotion.durationReduced, Duration.zero);

    List<double> points(Cubic curve) => [curve.a, curve.b, curve.c, curve.d];
    expect(points(KezinMotion.easingStandard), [0.2, 0, 0, 1]);
    expect(points(KezinMotion.easingEmphasized), [0.05, 0.7, 0.1, 1]);
    expect(points(KezinMotion.easingEnter), [0, 0, 0, 1]);
    expect(points(KezinMotion.easingExit), [0.3, 0, 1, 1]);
  });

  test('KezinFocus matches the Figma focus tokens', () {
    expect(KezinFocus.width, 2);
    expect(KezinFocus.offset, 0);
  });

  test('KezinElevation matches the Figma effect styles', () {
    List<List<double>> rows(List<KezinElevationShadow> level) => [
      for (final shadow in level)
        [shadow.opacity, shadow.y, shadow.blur, shadow.spread],
    ];

    expect(KezinElevation.level0, isEmpty);
    expect(rows(KezinElevation.level1), [
      [0.30, 1, 2, 0],
      [0.15, 1, 3, 1],
    ]);
    expect(rows(KezinElevation.level2), [
      [0.30, 1, 2, 0],
      [0.15, 2, 6, 2],
    ]);
    expect(rows(KezinElevation.level3), [
      [0.30, 1, 3, 0],
      [0.15, 4, 8, 3],
    ]);
    expect(rows(KezinElevation.level4), [
      [0.30, 2, 3, 0],
      [0.15, 6, 10, 4],
    ]);
    expect(rows(KezinElevation.level5), [
      [0.30, 4, 4, 0],
      [0.15, 8, 12, 6],
    ]);
  });
}
