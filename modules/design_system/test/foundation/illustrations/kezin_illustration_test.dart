import 'package:design_system/design_system.dart';
import 'package:design_system/src/foundation/illustrations/internal/kezin_illustration_color_mapper.dart';
import 'package:design_system/src/foundation/tokens/kezin_illustration_colors.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

/// Figma `Type` -> enum value name, typed by hand from
/// `Shared/Illustration/Status` (19 variants, read 2026-11-20).
const _catalog = <String, String>{
  'Success': 'success',
  'Warning': 'warning',
  'Error': 'error',
  'Info': 'info',
  'Pending': 'pending',
  'Offline': 'offline',
  'Server Error': 'serverError',
  'Empty': 'empty',
  'Not Found': 'notFound',
  'Celebrate': 'celebrate',
  'Age Restricted': 'ageRestricted',
  'Blocked': 'blocked',
  'Update Required': 'updateRequired',
  'Invite Invalid': 'inviteInvalid',
  'Rate Limited': 'rateLimited',
  'Deleting': 'deleting',
  'Location Off': 'locationOff',
  'Camera Off': 'cameraOff',
  'Photos Off': 'photosOff',
};

const _folder = 'assets/illustrations/status';

void main() {
  usePackageAssets();

  final boundaryKey = GlobalKey();

  Future<void> pumpIllustration(
    WidgetTester tester,
    Widget illustration, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? KezinTheme.light(),
        home: Center(
          child: RepaintBoundary(key: boundaryKey, child: illustration),
        ),
      ),
    );
  }

  /// Waits until the asset is decoded and painted.
  Future<void> settle(WidgetTester tester) async {
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    await tester.runAsync(
      () => (picture.bytesLoader as SvgAssetLoader).loadBytes(null),
    );
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
  }

  /// The distinct opaque RGB colours of the pumped illustration.
  Future<Set<int>> paintedColors(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data;
    });
    if (bytes == null) fail('the illustration was not rasterized');
    return {
      for (var i = 0; i < bytes.lengthInBytes; i += 4)
        if (bytes.getUint8(i + 3) == 0xFF) bytes.getUint32(i) >> 8,
    };
  }

  int rgb(Color color) => color.toARGB32() & 0xFFFFFF;

  test('each of the 19 Figma scenes is exactly one value, none extra', () {
    expect(_catalog, hasLength(19));
    expect({
      for (final scene in KezinIllustrations.values)
        scene.figmaType: scene.name,
    }, _catalog);
  });

  test('the asset folder holds the 19 files of the enum and nothing else', () {
    final files = [
      for (final file in packageDirectory(_folder).listSync())
        if (!file.uri.pathSegments.last.startsWith('.'))
          '$_folder/${file.uri.pathSegments.last}',
    ]..sort();
    expect(
      files,
      [
        for (final scene in KezinIllustrations.values) scene.assetPath,
      ]..sort(),
    );
  });

  test('every colour of every file, in any SVG form, is known', () {
    const props = 'fill|stroke|stop-color|flood-color|lighting-color|color';
    final attribute = RegExp('(?:^|\\s)($props)="([^"]*)"');
    final declaration = RegExp('(?:^|[;"\\s])($props)\\s*:\\s*([^;"]+)');
    final functional = RegExp(r'(?:rgba?|hsla?)\(', caseSensitive: false);
    final hex = RegExp(r'^#[0-9A-F]{6}$');
    for (final scene in KezinIllustrations.values) {
      final svg = packageFile(scene.assetPath).readAsStringSync();
      expect(functional.hasMatch(svg), isFalse, reason: scene.name);
      final values = [
        for (final match in attribute.allMatches(svg)) match.group(2) ?? '',
        for (final match in declaration.allMatches(svg))
          (match.group(2) ?? '').trim(),
      ];
      expect(values, isNotEmpty, reason: scene.name);
      for (final value in values) {
        if (value == 'none') continue;
        expect(value, matches(hex), reason: '${scene.name}: $value');
        final argb = 0xFF000000 | int.parse(value.substring(1), radix: 16);
        expect(
          KezinIllustrationColors.roles.containsKey(argb) ||
              KezinIllustrationColors.pinned.containsKey(argb),
          isTrue,
          reason: '${scene.name}: $value is unmapped',
        );
      }
    }
  });

  test('a colour is either a Kezin role or pinned, never both', () {
    expect(
      KezinIllustrationColors.roles.keys.toSet().intersection(
        KezinIllustrationColors.pinned.keys.toSet(),
      ),
      isEmpty,
    );
  });

  test('the colour mapper swaps a role colour and keeps the alpha', () {
    const mapper = KezinIllustrationColorMapper({
      KezinIllustrationRole.onSurface: Color(0xFF00FF00),
    });
    expect(
      mapper.substitute(null, 'path', 'stroke', const Color(0xFF1D1D1D)),
      const Color(0xFF00FF00),
    );
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0x801D1D1D)),
      const Color(0xFF00FF00).withValues(alpha: 0x80 / 0xFF),
    );
    // A pinned-palette colour stays in light, takes its DT value in dark.
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0xFFB7F1B9)),
      const Color(0xFFB7F1B9),
    );
    expect(
      const KezinIllustrationColorMapper(
        {},
        dark: true,
      ).substitute(null, 'path', 'fill', const Color(0xFFB7F1B9)),
      const Color(0xFF1D5128),
    );
    expect(
      mapper,
      isNot(
        const KezinIllustrationColorMapper({
          KezinIllustrationRole.onSurface: Color(0xFF00FF00),
        }, dark: true),
      ),
    );
    // A colour without a role, or a role without a colour, stays.
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0xFF123456)),
      const Color(0xFF123456),
    );
    expect(
      mapper.substitute(null, 'path', 'fill', const Color(0xFF5726D2)),
      const Color(0xFF5726D2),
    );
    expect(
      mapper,
      const KezinIllustrationColorMapper({
        KezinIllustrationRole.onSurface: Color(0xFF00FF00),
      }),
    );
    expect(
      mapper.hashCode,
      const KezinIllustrationColorMapper({
        KezinIllustrationRole.onSurface: Color(0xFF00FF00),
      }).hashCode,
    );
  });

  for (final scene in KezinIllustrations.values) {
    testWidgets('${scene.name} loads from the bundle and paints 240 x 180', (
      tester,
    ) async {
      await pumpIllustration(tester, KezinIllustration(scene));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(KezinIllustration)),
        const Size(240, 180),
      );
      expect(await paintedColors(tester), isNotEmpty);
    });
  }

  testWidgets('a custom width keeps the 4 : 3 ratio', (tester) async {
    await pumpIllustration(
      tester,
      const KezinIllustration(KezinIllustrations.empty, width: 160),
    );
    expect(
      tester.getSize(find.byType(KezinIllustration)),
      const Size(160, 120),
    );
  });

  for (final (name, theme) in [
    ('light', KezinTheme.light()),
    ('dark', KezinTheme.dark()),
  ]) {
    testWidgets('colours follow the $name theme', (tester) async {
      await pumpIllustration(
        tester,
        const KezinIllustration(KezinIllustrations.empty),
        theme: theme,
      );
      await settle(tester);

      final scheme = theme.colorScheme;
      final colors = await paintedColors(tester);
      // Empty: brand benches, tertiary-container lamp, on-surface lines.
      expect(colors, contains(rgb(scheme.onSurface)));
      expect(colors, contains(rgb(scheme.tertiaryContainer)));
      expect(
        colors,
        contains(theme.brightness == Brightness.dark ? 0xB69DF8 : 0x5726D2),
      );
      if (theme.brightness == Brightness.dark) {
        expect(colors, isNot(contains(0x1D1D1D)));
        expect(colors, isNot(contains(0xFFB84D)));
      }
    });
  }

  // Figma pins these scenes to its Green / Yellow / Blue palettes: fill
  // colours (Primary Container) in LT and DT.
  for (final (scene, light, dark) in [
    (KezinIllustrations.success, 0xB7F1B9, 0x1D5128),
    (KezinIllustrations.warning, 0xFFD57D, 0x6D5000),
    (KezinIllustrations.info, 0xADC3FE, 0x2E4578),
  ]) {
    for (final (name, theme) in [
      ('light', KezinTheme.light()),
      ('dark', KezinTheme.dark()),
    ]) {
      testWidgets('${scene.name} keeps its Figma palette in $name', (
        tester,
      ) async {
        await pumpIllustration(tester, KezinIllustration(scene), theme: theme);
        await settle(tester);

        final colors = await paintedColors(tester);
        final isDark = theme.brightness == Brightness.dark;
        expect(colors, contains(isDark ? dark : light));
        expect(colors, isNot(contains(isDark ? light : dark)));
        expect(
          colors,
          isNot(contains(rgb(theme.colorScheme.primaryContainer))),
        );
      });
    }
  }

  test('the width must be finite and positive', () {
    for (final width in [0.0, -1.0, double.infinity]) {
      expect(
        () => KezinIllustration(KezinIllustrations.empty, width: width),
        throwsAssertionError,
        reason: '$width',
      );
    }
  });

  testWidgets('decorative unless labelled', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIllustration(
      tester,
      const KezinIllustration(KezinIllustrations.offline, semanticLabel: ''),
    );
    expect(
      find.descendant(
        of: find.byType(KezinIllustration),
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && (widget.properties.image ?? false),
        ),
      ),
      findsNothing,
    );

    await pumpIllustration(
      tester,
      const KezinIllustration(
        KezinIllustrations.offline,
        semanticLabel: 'Нет соединения',
      ),
    );
    expect(find.bySemanticsLabel('Нет соединения'), findsOneWidget);
    handle.dispose();
  });
}
