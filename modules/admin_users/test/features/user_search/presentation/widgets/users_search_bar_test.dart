import 'package:admin_users/src/features/user_search/presentation/widgets/users_search_bar.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_users.dart';

void main() {
  late List<String> searches;

  setUp(() => searches = []);

  Future<void> pumpBar(
    WidgetTester tester, {
    String? active,
    String? initial,
  }) => pumpUsers(
    tester,
    UsersSearchBar(
      activeSearch: active,
      initialValue: initial,
      onSearch: searches.add,
    ),
  );

  Finder searchButton() => find.widgetWithText(KezinButton, 'Search');

  bool disabled(WidgetTester tester) =>
      tester.widget<KezinButton>(searchButton()).onPressed == null;

  testWidgets('Search is disabled for an empty text', (tester) async {
    await pumpBar(tester);
    expect(disabled(tester), isTrue);

    await tester.enterText(find.byType(EditableText), '   ');
    await tester.pump();
    expect(disabled(tester), isTrue);
  });

  testWidgets('Search is disabled for the text already searched', (
    tester,
  ) async {
    await pumpBar(tester, active: 'Aigerim', initial: 'Aigerim');
    expect(disabled(tester), isTrue);

    await tester.enterText(find.byType(EditableText), 'Aigerim S');
    await tester.pump();
    expect(disabled(tester), isFalse);
  });

  testWidgets('the button and Enter send the trimmed text', (tester) async {
    await pumpBar(tester);

    await tester.enterText(find.byType(EditableText), '  +77010000001 ');
    await tester.pump();
    await tester.tap(searchButton());
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(searches, ['+77010000001', '+77010000001']);
  });

  testWidgets('Enter on an empty text sends nothing', (tester) async {
    await pumpBar(tester);

    await tester.tap(find.byType(EditableText));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(searches, isEmpty);
  });

  testWidgets('emptying the field by hand resets an active search', (
    tester,
  ) async {
    await pumpBar(tester, active: 'Aigerim', initial: 'Aigerim');

    await tester.enterText(find.byType(EditableText), '');
    await tester.pump();

    expect(searches, ['']);
  });

  testWidgets('clearing an active search sends exactly one empty search', (
    tester,
  ) async {
    await pumpBar(tester, active: 'Aigerim', initial: 'Aigerim');

    await tester.tap(
      find.bySemanticsLabel(RegExp('clear', caseSensitive: false)),
    );
    await tester.pump();

    expect(searches, ['']);
  });

  testWidgets('clearing without an active search sends one empty search', (
    tester,
  ) async {
    await pumpBar(tester);
    await tester.enterText(find.byType(EditableText), 'Aigerim');
    await tester.pump();
    expect(searches, isEmpty);

    await tester.tap(
      find.bySemanticsLabel(RegExp('clear', caseSensitive: false)),
    );
    await tester.pump();

    expect(searches, ['']);
  });
}
