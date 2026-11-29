import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Future<void> Function() onRefresh,
  double edgeOffset = 0,
}) => tester.pumpWidget(
  MaterialApp(
    theme: KezinTheme.light(),
    home: Scaffold(
      body: KezinRefreshIndicator(
        onRefresh: onRefresh,
        edgeOffset: edgeOffset,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [SizedBox(height: 200)],
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a pull down reloads the content', (tester) async {
    var refreshed = 0;
    await _pump(tester, onRefresh: () async => refreshed++);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(refreshed, 1);
  });

  testWidgets('the spinner slides out of the edge offset from the first pull', (
    tester,
  ) async {
    await _pump(tester, onRefresh: () async {}, edgeOffset: 200);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();

    final reveal = find.byKey(const ValueKey('kezin_refresh_reveal'));
    expect(reveal, findsOneWidget);
    expect(tester.getTopLeft(reveal).dy, 200);
    expect(tester.getSize(reveal).height, greaterThan(0));
    expect(
      tester.getSize(reveal).height,
      lessThan(tester.getSize(find.byType(KezinActionSpinner)).height),
    );
    final spinner = tester.widget<KezinActionSpinner>(
      find.byType(KezinActionSpinner),
    );
    // Fully opaque from the start: no fade-in.
    expect(spinner.color.a, 1);

    await gesture.up();
    await tester.pumpAndSettle();
  });
}
