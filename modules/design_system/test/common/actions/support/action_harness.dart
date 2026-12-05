import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A label too long for any of the tested widths.
const longLabel =
    'Подтвердить участие во встрече и отправить уведомление организатору '
    'со всеми подробностями';

/// Pumps [child] in a Kezin-themed app of [width] × 800 logical pixels,
/// laid out by [layout] (centred by default).
Future<void> pumpAction(
  WidgetTester tester,
  Widget child, {
  double width = 440,
  double textScale = 1,
  Locale locale = const Locale('en'),
  ThemeData? theme,
  Widget Function(Widget child)? layout,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? KezinTheme.light(),
      locale: locale,
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app ?? const SizedBox.shrink(),
      ),
      home: Material(
        child: layout == null ? Center(child: child) : layout(child),
      ),
    ),
  );
}

/// The frame of the only action under [of], or of the only action.
KezinActionFrame frameOf(WidgetTester tester, [Finder? of]) =>
    tester.widget<KezinActionFrame>(
      of == null
          ? find.byType(KezinActionFrame)
          : find.descendant(of: of, matching: find.byType(KezinActionFrame)),
    );

/// Size of the visual box of the only action under [of].
Size visualSize(WidgetTester tester, [Finder? of]) => tester.getSize(
  of == null
      ? find.byType(KezinActionFrame)
      : find.descendant(of: of, matching: find.byType(KezinActionFrame)),
);

/// The color scheme of the pumped app.
ColorScheme schemeOf(WidgetTester tester) =>
    tester.element(find.byType(KezinActionFrame).first).kezinColors;

/// The focus ring decoration currently painted by the only action, or null.
ShapeDecoration? focusRingOf(WidgetTester tester) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(KezinActionFrame),
      matching: find.byType(DecoratedBox),
    ),
  );
  for (final box in boxes) {
    final decoration = box.decoration;
    if (box.position == DecorationPosition.foreground &&
        decoration is ShapeDecoration) {
      return decoration;
    }
  }
  return null;
}

/// Whether every Text with [data] ran out of space and was ellipsized.
bool isEllipsized(WidgetTester tester, String data) => tester
    .renderObjectList<RenderParagraph>(find.text(data))
    .every((paragraph) => paragraph.didExceedMaxLines);

/// The node that carries the semantics of the only action of [type]: the
/// container of its frame.
Finder semanticsOf(Type type) =>
    find.descendant(of: find.byType(type), matching: find.byType(InkWell));

/// Every action frame in the tree.
final Finder actionFrame = find.byType(KezinActionFrame);
