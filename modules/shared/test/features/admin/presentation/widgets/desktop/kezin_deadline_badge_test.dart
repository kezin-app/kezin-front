import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

KezinDeadlineBadge _badge({
  KezinDeadlineTone tone = KezinDeadlineTone.normal,
  String? marker,
}) => KezinDeadlineBadge(
  deadlineLabel: 'Legal deadline',
  relativeLabel: 'in 3 days',
  absoluteLabel: '1 Dec, 10:00',
  tone: tone,
  markerLabel: marker,
);

void main() {
  usePackageAssets();
  final scheme = KezinTheme.light().colorScheme;

  group('KezinDeadlineBadge', () {
    testWidgets('a normal deadline shows both times and no marker', (
      tester,
    ) async {
      await pumpProduct(tester, _badge());
      expect(find.text('in 3 days'), findsOneWidget);
      expect(find.text('1 Dec, 10:00'), findsOneWidget);
      expect(find.byType(KezinStatusLabel), findsNothing);
      expect(
        tester.widget<Text>(find.text('in 3 days')).style?.color,
        scheme.onSurface,
      );
    });

    testWidgets('an alerted deadline shows the 80 % marker text', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        _badge(tone: KezinDeadlineTone.alerted, marker: '80 % used'),
      );
      expect(find.text('80 % used'), findsOneWidget);
      expect(
        tester.widget<KezinStatusLabel>(find.byType(KezinStatusLabel)).tone,
        KezinStatusTone.warning,
      );
      expect(
        tester.widget<Text>(find.text('in 3 days')).style?.color,
        scheme.onSurface,
      );
    });

    testWidgets('an overdue deadline is red with a text label', (tester) async {
      await pumpProduct(
        tester,
        _badge(tone: KezinDeadlineTone.overdue, marker: 'Overdue'),
      );
      expect(find.text('Overdue'), findsOneWidget);
      expect(
        tester.widget<KezinStatusLabel>(find.byType(KezinStatusLabel)).tone,
        KezinStatusTone.error,
      );
      expect(
        tester.widget<Text>(find.text('in 3 days')).style?.color,
        scheme.error,
      );
    });

    testWidgets('is one semantics node with the name, marker and times', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpProduct(
        tester,
        _badge(tone: KezinDeadlineTone.overdue, marker: 'Overdue'),
      );
      expect(
        find.bySemanticsLabel(
          'Legal deadline, Overdue, in 3 days, 1 Dec, 10:00',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    test('a marker is required exactly when the deadline is not normal', () {
      expect(
        () => KezinDeadlineBadge(
          deadlineLabel: 'Legal deadline',
          relativeLabel: 'in 3 days',
          absoluteLabel: '1 Dec',
          tone: KezinDeadlineTone.overdue,
        ),
        throwsAssertionError,
      );
      expect(
        () => KezinDeadlineBadge(
          deadlineLabel: 'Legal deadline',
          relativeLabel: 'in 3 days',
          absoluteLabel: '1 Dec',
          markerLabel: 'Overdue',
        ),
        throwsAssertionError,
      );
    });
  });
}
