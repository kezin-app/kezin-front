import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

void main() {
  group('KezinAvatar', () {
    testWidgets('progress draws a determinate ring; null spins', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const KezinAvatar(name: 'Б Е', loading: true, progress: 0.4),
      );
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        0.4,
      );
      expect(
        tester.getSemantics(find.byType(KezinAvatar)).value,
        'Loading',
      );
      await pumpAction(tester, const KezinAvatar(name: 'Б Е', loading: true));
      expect(
        tester
            .widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            )
            .value,
        isNull,
      );
      handle.dispose();
    });

    testWidgets('only a dot badge fits the slot', (tester) async {
      await pumpAction(
        tester,
        const KezinAvatar(name: 'Б Е', badge: KezinBadge.count(3)),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('without alt or name it is left out of semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(tester, const KezinAvatar());
      expect(
        find.descendant(
          of: find.byType(KezinAvatar),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && (widget.properties.image ?? false),
          ),
        ),
        findsNothing,
      );
      handle.dispose();
    });
  });

  group('KezinAvatarStack', () {
    testWidgets('draws every avatar Small with a border', (tester) async {
      await pumpAction(
        tester,
        const KezinAvatarStack(
          avatars: [
            KezinAvatar(size: KezinAvatarSize.extraLarge, name: 'А Б'),
            KezinAvatar(name: 'В Г'),
          ],
        ),
      );
      for (final avatar in tester.widgetList<KezinAvatar>(
        find.byType(KezinAvatar),
      )) {
        expect(avatar.size, KezinAvatarSize.small);
        expect(avatar.showBorder, isTrue);
      }
      expect(
        tester.getSize(find.byType(KezinAvatar).first),
        const Size.square(32),
      );
    });

    testWidgets('an empty overflow is skipped; "+N" is read without a name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const KezinAvatarStack(
          avatars: [KezinAvatar(name: 'А Б')],
          overflow: '',
        ),
      );
      expect(find.text(''), findsNothing);
      await pumpAction(
        tester,
        const KezinAvatarStack(
          avatars: [KezinAvatar(name: 'А Б')],
          overflow: '+3',
        ),
      );
      expect(find.bySemanticsLabel('+3'), findsOneWidget);
      expect(find.bySemanticsLabel('А Б'), findsNothing);
      handle.dispose();
    });
  });

  group('KezinBadge', () {
    test('isVisible: a dot always, a count above 0', () {
      expect(const KezinBadge.dot().isVisible, isTrue);
      expect(const KezinBadge.count(1).isVisible, isTrue);
      expect(const KezinBadge.count(0).isVisible, isFalse);
    });
  });

  group('KezinStatusLabel', () {
    testWidgets('lays out in an unbounded width', (tester) async {
      await pumpAction(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [KezinStatusLabel(label: 'Активен')],
        ),
        layout: (child) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Активен'), findsOneWidget);
    });
  });
}
