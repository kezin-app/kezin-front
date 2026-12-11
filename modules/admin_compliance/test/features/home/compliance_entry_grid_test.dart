import 'package:admin_compliance/src/features/home/domain/entities/compliance_entry.dart';
import 'package:admin_compliance/src/features/home/presentation/widgets/compliance_home_view.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_compliance.dart';

void main() {
  Future<List<Rect>> cardsAt(WidgetTester tester, double width) async {
    await pumpCompliance(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: const ComplianceEntryGrid(entries: ComplianceEntry.values),
        ),
      ),
    );
    return [
      for (final card in find.byType(KezinCard).evaluate())
        tester.getRect(find.byWidget(card.widget)),
    ];
  }

  testWidgets('three equal cards fill a wide page, the row shares a height', (
    tester,
  ) async {
    final cards = await cardsAt(tester, 1112);
    expect(cards.first.left, 0);
    expect(cards[2].right, moreOrLessEquals(1112));
    expect(cards.take(3).map((card) => card.top).toSet(), hasLength(1));
    expect(cards.take(3).map((card) => card.height).toSet(), hasLength(1));
    expect(cards[3].top, greaterThan(cards.first.bottom));
  });

  testWidgets('two cards in a row on a narrow page', (tester) async {
    final cards = await cardsAt(tester, 720);
    expect(cards[1].right, moreOrLessEquals(720));
    expect(cards[2].top, greaterThan(cards.first.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('every card shows an arrow: it opens a screen', (tester) async {
    final cards = await cardsAt(tester, 1112);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is KezinIcon && widget.icon == KezinIcons.arrowForward,
      ),
      findsNWidgets(cards.length),
    );
  });
}
