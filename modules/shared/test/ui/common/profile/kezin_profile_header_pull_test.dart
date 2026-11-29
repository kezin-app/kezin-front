import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

Future<void> _pump(WidgetTester tester, {bool refreshing = false}) async {
  tester.view.physicalSize = const Size(390, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: KezinTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      home: Scaffold(
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: KezinProfileHeader(
                view: KezinProfileView.own,
                name: 'Айдана К.',
                refreshing: refreshing,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 1200)),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the cover stays while the page is pulled down', (tester) async {
    await _pump(tester);
    final cover = find.byType(KezinCoverArt);
    final name = find.text('Айдана К.');
    final coverTop = tester.getTopLeft(cover).dy;
    final nameTop = tester.getTopLeft(name).dy;

    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(0, 120));
    await tester.pump();

    expect(tester.getTopLeft(cover).dy, coverTop);
    expect(tester.getTopLeft(name).dy, greaterThan(nameTop));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('refreshing moves the name down by the refresh gap', (
    tester,
  ) async {
    await _pump(tester);
    final before = tester.getTopLeft(find.text('Айдана К.')).dy;

    await _pump(tester, refreshing: true);
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Айдана К.')).dy - before,
      KezinProfileHeader.refreshGap,
    );
  });

  test('pinned extent is the cover with the avatar row', () {
    // 390 / 3 = 130 cover, 88 ring minus a fifth of the cover as overlap.
    expect(KezinProfileHeader.pinnedExtent(390), closeTo(130 + 88 - 26, 0.01));
  });
}
