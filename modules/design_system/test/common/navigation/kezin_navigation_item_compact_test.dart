import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_frame.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

void main() {
  usePackageAssets();

  Widget item({
    bool selected = false,
    VoidCallback? onPressed,
    KezinBadge? badge,
    KezinNavigationItemLayout layout = KezinNavigationItemLayout.horizontal,
  }) => SizedBox(
    width: 64,
    child: KezinNavigationItem(
      label: 'Пользователи',
      icon: KezinIcons.person,
      selectedIcon: KezinIcons.person,
      selected: selected,
      onPressed: onPressed,
      badge: badge,
      layout: layout,
      showLabel: false,
    ),
  );

  testWidgets('icon only, 64 × 48, label as accessible name and tooltip', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpDesktop(tester, item(onPressed: () => taps++));
    expect(find.text('Пользователи'), findsNothing);
    expect(find.byType(KezinIcon), findsOneWidget);
    expect(find.byType(KezinTooltip), findsOneWidget);
    expect(
      tester.getSize(find.byType(KezinNavigationItem)),
      const Size(64, 48),
    );
    final icon = tester.getCenter(find.byType(KezinIcon));
    expect(icon, tester.getCenter(find.byType(KezinNavigationItem)));
    expect(find.bySemanticsLabel('Пользователи'), findsOneWidget);
    // The label is announced once: no tooltip on top of the name.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Пользователи')).tooltip,
      isEmpty,
    );
    await tester.tap(find.byType(KezinNavigationItem));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('selected on Secondary Container; badge at the icon', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpDesktop(
      tester,
      item(
        selected: true,
        onPressed: () {},
        badge: const KezinBadge.dot(
          size: KezinBadgeSize.small,
          tone: KezinBadgeTone.error,
          semanticLabel: 'Есть новое',
        ),
      ),
    );
    final scheme = KezinTheme.light().colorScheme;
    final frame = tester.widget<KezinActionFrame>(
      find.byType(KezinActionFrame),
    );
    expect(frame.style.background, scheme.secondaryContainer);
    expect(frame.style.content, scheme.onSecondaryContainer);
    final badge = tester.getRect(find.byType(KezinBadge));
    final icon = tester.getRect(find.byType(KezinIcon));
    expect(badge.top, icon.top);
    expect(badge.right, icon.right);
    expect(find.bySemanticsLabel('Пользователи\nЕсть новое'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('vertical layout ignores showLabel', (tester) async {
    await pumpDesktop(
      tester,
      SizedBox(
        width: 80,
        child: item(
          onPressed: () {},
          layout: KezinNavigationItemLayout.vertical,
        ),
      ),
    );
    expect(find.text('Пользователи'), findsOneWidget);
  });
}
