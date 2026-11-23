import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../../../support/product_harness.dart';

const _meet = 'Сбор: парковка у Медеу';
const _visit = 'Активность: Көк-Жайлау';

/// A stand-in for the feature's OpenStreetMap layer.
class _FakeMap extends StatelessWidget {
  const _FakeMap();

  @override
  Widget build(BuildContext context) => const Stack(
    children: [
      PositionedDirectional(
        start: 96,
        top: 120,
        child: KezinMapMarker(kind: KezinMapMarkerKind.meet),
      ),
      PositionedDirectional(
        end: 120,
        top: 40,
        child: KezinMapMarker(kind: KezinMapMarkerKind.visit),
      ),
    ],
  );
}

KezinMapPreview _preview({
  KezinMapTarget target = KezinMapTarget.both,
  bool map = true,
  VoidCallback? onRoute,
  VoidCallback? onAttributionTap,
  String? meetLabel = _meet,
}) => KezinMapPreview(
  target: target,
  map: map ? const _FakeMap() : null,
  meetLabel: meetLabel,
  visitLabel: _visit,
  routeLabel: 'Маршрут',
  onRoute: onRoute,
  onAttributionTap: onAttributionTap,
);

void main() {
  usePackageAssets();
  final theme = KezinTheme.light();
  final brand = theme.extension<KezinBrandColors>()?.brand;

  testWidgets('both: two distinct labelled markers and the attribution', (
    tester,
  ) async {
    await pumpProduct(tester, _preview(), width: 560);
    expect(find.text(_meet), findsOneWidget);
    expect(find.text(_visit), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    final markers = tester
        .widgetList<KezinMapMarker>(find.byType(KezinMapMarker))
        .toList();
    expect(markers.where((m) => m.small), hasLength(2));
    // Map area 240 high.
    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.byType(_FakeMap),
                  matching: find.byType(SizedBox),
                )
                .first,
          )
          .height,
      KezinSize.mapPreviewHeight,
    );
  });

  testWidgets('markers differ in colour and glyph', (tester) async {
    await pumpProduct(
      tester,
      const Row(
        children: [
          KezinMapMarker(kind: KezinMapMarkerKind.meet),
          KezinMapMarker(kind: KezinMapMarkerKind.visit),
        ],
      ),
    );
    final icons = tester.widgetList<KezinIcon>(find.byType(KezinIcon)).toList();
    expect(icons.map((icon) => icon.icon), [
      KezinIcons.person,
      KezinIcons.mapPin,
    ]);
    final fills = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(KezinMapMarker),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => (box.decoration as ShapeDecoration).color)
        .toList();
    expect(fills, [theme.colorScheme.primary, brand]);
    expect(
      tester.getSize(find.byType(KezinMapMarker).first),
      const Size.square(KezinSize.mapMarker),
    );
  });

  testWidgets('targets show only their labels', (tester) async {
    await pumpProduct(tester, _preview(target: KezinMapTarget.visit));
    expect(find.text(_visit), findsOneWidget);
    expect(find.text(_meet), findsNothing);
    await pumpProduct(tester, _preview(target: KezinMapTarget.meet));
    expect(find.text(_meet), findsOneWidget);
    expect(find.text(_visit), findsNothing);
  });

  testWidgets('no map: «Карта недоступна», attribution stays', (
    tester,
  ) async {
    await pumpProduct(tester, _preview(map: false));
    expect(find.text('Карта недоступна'), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(find.text(_visit), findsOneWidget);
  });

  testWidgets('Route hands off through the callback; hidden without it', (
    tester,
  ) async {
    var routes = 0;
    await pumpProduct(tester, _preview(onRoute: () => routes++));
    final button = tester.widget<KezinButton>(find.byType(KezinButton));
    expect(button.type, KezinButtonType.outlined);
    expect(button.trailingIcon, KezinIcons.openInNew);
    await tester.tap(find.text('Маршрут'));
    expect(routes, 1);
    await pumpProduct(tester, _preview());
    expect(find.byType(KezinButton), findsNothing);
    expect(find.text('Схема маршрута'), findsNothing);
  });

  testWidgets('unbounded width 560; 320 × 2 does not overflow', (
    tester,
  ) async {
    await pumpProduct(tester, _preview(), width: null);
    expect(tester.getSize(find.byType(KezinMapPreview)).width, 560);
    await pumpProduct(
      tester,
      _preview(onRoute: () {}),
      width: 320,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('marker semantics name the place', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(
      tester,
      const KezinMapMarker(
        kind: KezinMapMarkerKind.meet,
        semanticLabel: _meet,
      ),
    );
    expect(find.bySemanticsLabel(_meet), findsOneWidget);
    handle.dispose();
  });

  testWidgets('each label row has the legend marker of its kind', (
    tester,
  ) async {
    await pumpProduct(tester, _preview());
    for (final (label, kind) in [
      (_meet, KezinMapMarkerKind.meet),
      (_visit, KezinMapMarkerKind.visit),
    ]) {
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byType(Row),
      );
      final marker = tester.widget<KezinMapMarker>(
        find.descendant(of: row.first, matching: find.byType(KezinMapMarker)),
      );
      expect(marker.kind, kind, reason: label);
      expect(marker.small, isTrue);
    }
  });

  testWidgets('an empty label counts as none', (tester) async {
    await pumpProduct(
      tester,
      _preview(target: KezinMapTarget.visit, meetLabel: ''),
    );
    expect(find.byType(KezinMapMarker).evaluate().length, 3);
    expect(
      () => KezinMapPreview(
        target: KezinMapTarget.both,
        meetLabel: _runtimeEmpty(),
        visitLabel: _visit,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('attribution is a link with onAttributionTap', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpProduct(tester, _preview(onAttributionTap: () => taps++));
    expect(find.byType(KezinLink), findsOneWidget);
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('© OpenStreetMap contributors'),
      ),
      isSemantics(isLink: true, hasTapAction: true),
    );
    await tester.tap(find.text('© OpenStreetMap contributors'));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('Route says it opens the maps app', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _preview(onRoute: () {}));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Маршрут')),
      isSemantics(isButton: true, hint: 'Откроет приложение карт'),
    );
    handle.dispose();
  });

  testWidgets('RTL: attribution at the bottom end (left), labels mirror', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _preview(onRoute: () {}),
      width: 560,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    final box = tester.getRect(find.byType(KezinMapPreview));
    final attribution = tester.getRect(
      find.text('© OpenStreetMap contributors'),
    );
    expect(attribution.left - box.left, lessThan(box.width / 2));
    final marker = tester.getRect(find.byType(KezinMapMarker).at(2));
    expect(marker.right, closeTo(box.right, 1));
  });

  productGoldens(
    'map_preview',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        _preview(onRoute: () {}),
        _preview(target: KezinMapTarget.visit, map: false),
      ],
    ),
  );
}

/// An empty string the compiler cannot fold, so asserts run at runtime.
String _runtimeEmpty() => List.filled(0, 'x').join();
