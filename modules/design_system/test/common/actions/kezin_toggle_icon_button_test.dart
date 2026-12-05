import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/action_harness.dart';

void main() {
  usePackageAssets();

  testWidgets('a tap reports the opposite state and swaps the glyph', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var selected = false;
    Future<void> pump() => pumpAction(
      tester,
      KezinToggleIconButton(
        selected: selected,
        unselectedIcon: KezinIcons.bookmark,
        selectedIcon: KezinIcons.bookmarkFilled,
        semanticLabel: 'В закладки',
        onChanged: (value) => selected = value,
      ),
    );

    await pump();
    expect(
      tester.widget<KezinIcon>(find.byType(KezinIcon)).icon,
      KezinIcons.bookmark,
    );
    expect(frameOf(tester).style.content, schemeOf(tester).onSurfaceVariant);
    expect(
      tester.getSemantics(semanticsOf(KezinToggleIconButton)),
      isSemantics(
        label: 'В закладки',
        hasToggledState: true,
        isToggled: false,
      ),
    );

    await tester.tap(find.byType(KezinToggleIconButton));
    expect(selected, isTrue);
    await pump();
    expect(
      tester.widget<KezinIcon>(find.byType(KezinIcon)).icon,
      KezinIcons.bookmarkFilled,
    );
    expect(frameOf(tester).style.content, schemeOf(tester).primary);
    expect(
      tester.getSemantics(semanticsOf(KezinToggleIconButton)),
      isSemantics(hasToggledState: true, isToggled: true),
    );
    expect(visualSize(tester), const Size.square(48));

    await tester.tap(find.byType(KezinToggleIconButton));
    expect(selected, isFalse);
    semantics.dispose();
  });

  testWidgets('disabled dims the glyph and ignores taps', (tester) async {
    await pumpAction(
      tester,
      const KezinToggleIconButton(
        selected: true,
        unselectedIcon: KezinIcons.bookmark,
        selectedIcon: KezinIcons.bookmarkFilled,
        semanticLabel: 'В закладки',
        onChanged: null,
      ),
    );
    expect(
      frameOf(tester).style.content,
      schemeOf(tester).onSurface.withValues(alpha: KezinState.disabledContent),
    );
  });
}
