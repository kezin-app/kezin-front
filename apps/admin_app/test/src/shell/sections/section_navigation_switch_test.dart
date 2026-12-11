import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';
import '../../../support/shell_harness.dart';

/// Switching between the screens of a section (BRQ-13 4.2, R11) keeps the
/// section navigation where it is: from the first frame it lists the same
/// screens at the same place, and no page transition moves it.
void main() {
  usePackageAssets();

  late ShellHarness harness;

  setUp(() async => harness = await ShellHarness.create());
  tearDown(() => harness.dispose());

  Finder link(String label) => find.descendant(
    of: find.byType(KezinSectionNavigation),
    matching: find.text(label),
  );

  const sections = {
    AdminSection.users: ['Users', 'Deletions', 'Staff accounts'],
    AdminSection.moderation: ['Queue', 'Age reviews', 'Alerts', 'Stop words'],
    AdminSection.metrics: ['Metrics', 'Funnel', 'Users from Kazakhstan'],
  };

  for (final MapEntry(key: section, value: labels) in sections.entries) {
    testWidgets('${section.name}: only the content changes', (tester) async {
      await harness.pump(tester, initialPath: sectionPath(section));
      await harness.signIn(tester, AdminStaffRole.superAdmin);
      await tester.pump(const Duration(seconds: 1));
      await ShellHarness.settle(tester);

      List<Rect> places() => [
        for (final label in labels) tester.getRect(link(label)),
      ];
      final before = places();

      // Forward through every screen, then back to the first one.
      for (final label in [...labels.skip(1), labels.first]) {
        await tester.tap(link(label));
        // The router answers in a microtask; the next frame has the screen.
        await tester.pump();
        for (var frame = 0; frame < 5; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(
            find.byType(KezinSectionNavigation),
            findsOneWidget,
            reason: '$label, frame $frame',
          );
          expect(places(), before, reason: '$label, frame $frame');
          final navigation = tester.widget<KezinSectionNavigation>(
            find.byType(KezinSectionNavigation),
          );
          expect(navigation.links[navigation.selectedIndex].label, label);
          expect(
            tester.hasRunningTransition(),
            isFalse,
            reason: '$label, frame $frame',
          );
        }
        await tester.pump(const Duration(seconds: 1));
        await ShellHarness.settle(tester);
        expect(places(), before, reason: '$label, loaded');
      }
    });
  }
}

extension on WidgetTester {
  /// Whether the page that holds the section navigation is still animating.
  bool hasRunningTransition() {
    final route = ModalRoute.of(element(find.byType(KezinSectionNavigation)));
    return !(route?.animation?.isCompleted ?? true);
  }
}
