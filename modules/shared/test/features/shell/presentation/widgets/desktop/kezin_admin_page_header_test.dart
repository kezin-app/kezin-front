import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/shell_harness.dart';

KezinSectionNavigation _navigation({
  int selected = 0,
  int count = 3,
  ValueChanged<String>? onOpened,
}) => KezinSectionNavigation(
  semanticLabel: 'Metrics screens',
  selectedIndex: selected,
  links: [
    for (final label in [
      'Metrics',
      'Funnel',
      'Users from Kazakhstan',
    ].take(count))
      KezinSectionLink(label: label, onPressed: () => onOpened?.call(label)),
  ],
);

KezinButton _button(String label, KezinButtonType type) =>
    KezinButton(label: label, type: type, onPressed: () {});

void main() {
  usePackageAssets();

  Future<void> pumpPage(
    WidgetTester tester,
    Widget header, {
    double width = 1112,
    double textScale = 1,
  }) => pumpShell(
    tester,
    size: const Size(1440, 900),
    textScale: textScale,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: header),
    ),
  );

  testWidgets('every block starts at the left edge; actions end at the right', (
    tester,
  ) async {
    await pumpPage(
      tester,
      KezinAdminPageHeader(
        title: 'Attendance metrics',
        description: 'Attendance figures of a period.',
        note: 'Recalculated today',
        onBack: () {},
        navigation: _navigation(),
        actions: [
          _button('Refresh', KezinButtonType.text),
          _button('Add', KezinButtonType.primary),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    for (final finder in [
      find.byType(KezinPressable),
      find.text('Attendance metrics'),
      find.text('Attendance figures of a period.'),
      find.text('Recalculated today'),
      find.byType(KezinNavigationTab).first,
    ]) {
      expect(tester.getRect(finder).left, 0, reason: '$finder');
    }
    expect(tester.getRect(find.byType(KezinButton).last).right, 1112);
    expect(
      {
        for (final button in tester.widgetList(find.byType(KezinButton)))
          tester.getSize(find.byWidget(button)).height,
      },
      {KezinSize.buttonMedium},
    );
    // Order: back, navigation, title, description, note.
    final tops = [
      tester.getTopLeft(find.text('Back')).dy,
      tester.getTopLeft(find.byType(KezinSectionNavigation)).dy,
      tester.getTopLeft(find.text('Attendance metrics')).dy,
      tester.getTopLeft(find.text('Attendance figures of a period.')).dy,
      tester.getTopLeft(find.text('Recalculated today')).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('the title starts where a table and its header start', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Column(
        children: [
          const KezinAdminPageHeader(title: 'Places', recordCount: 8),
          KezinTable<int>(
            header: const KezinTableHeader(title: 'By day'),
            columns: [
              KezinTableColumn(
                label: 'Day',
                cellBuilder: (_, row) => KezinTableCell.text('$row'),
              ),
            ],
            rows: const [1],
            empty: const KezinTableMessage(title: 'Empty'),
          ),
        ],
      ),
    );
    expect(tester.getRect(find.text('Places')).left, 0);
    expect(tester.getRect(find.text('By day')).left, 0);
    expect(tester.getRect(find.byType(KezinTable<int>)).left, 0);
    expect(find.text('8'), findsOneWidget);
  });

  testWidgets('status labels follow the title and wrap under a long one', (
    tester,
  ) async {
    Widget header(String title) => KezinAdminPageHeader(
      title: title,
      recordCount: 2,
      labels: const [
        KezinStatusLabel(label: 'Draft'),
        KezinStatusLabel(label: 'Private'),
      ],
      actions: [_button('Refresh', KezinButtonType.text)],
    );
    await pumpPage(tester, header('Terms'));
    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('Terms'));
    final draft = tester.getRect(find.byType(KezinStatusLabel).first);
    final last = tester.getRect(find.byType(KezinStatusLabel).last);
    expect(draft.left, greaterThan(title.right));
    expect(draft.center.dy, closeTo(title.center.dy, 1));
    expect(last.center.dy, closeTo(title.center.dy, 1));

    await pumpPage(tester, header('A long title ' * 8), width: 600);
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byType(KezinStatusLabel).last).dy,
      greaterThan(tester.getTopLeft(find.textContaining('A long')).dy),
    );
  });

  testWidgets('back: a button above the title, with the name it is given', (
    tester,
  ) async {
    var backs = 0;
    final semantics = tester.ensureSemantics();
    await pumpPage(
      tester,
      KezinAdminPageHeader(
        title: 'Case C-1',
        onBack: () => backs++,
        backLabel: 'Moderation queue',
      ),
    );
    await tester.tap(find.text('Moderation queue'));
    expect(backs, 1);
    expect(
      tester.getSemantics(find.text('Moderation queue')),
      isSemantics(label: 'Moderation queue', isButton: true),
    );
    expect(
      tester.getSemantics(find.text('Case C-1')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('navigation: links by content width, the shown one selected', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final opened = <String>[];
    await pumpPage(
      tester,
      KezinAdminPageHeader(
        title: 'Title',
        navigation: _navigation(selected: 1, onOpened: opened.add),
      ),
    );
    final links = [
      for (final tab in tester.widgetList(find.byType(KezinNavigationTab)))
        tester.getSize(find.byWidget(tab)).width,
    ];
    expect(links.reduce((a, b) => a + b), lessThan(1112));
    expect(
      tester.getSize(find.byType(KezinSectionNavigation)).width,
      1112,
    );
    await tester.tap(find.text('Metrics'));
    await tester.tap(find.text('Funnel'));
    expect(opened, ['Metrics']);
    expect(
      tester.getSemantics(find.text('Funnel')),
      isSemantics(isLink: true, isSelected: true),
    );
    final landmark = tester.getSemantics(
      find.bySemanticsLabel('Metrics screens'),
    );
    expect(landmark.role, SemanticsRole.navigation);
    semantics.dispose();
  });

  testWidgets('navigation: arrows move focus, Enter opens', (tester) async {
    final opened = <String>[];
    await pumpPage(
      tester,
      KezinAdminPageHeader(
        title: 'Title',
        navigation: _navigation(onOpened: opened.add),
      ),
    );
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.arrowRight);
    await pressKey(tester, LogicalKeyboardKey.enter);
    expect(opened, ['Funnel']);
  });

  testWidgets('a role with one screen sees no navigation', (tester) async {
    await pumpPage(
      tester,
      KezinAdminPageHeader(title: 'Title', navigation: _navigation(count: 1)),
    );
    expect(find.byType(KezinNavigationTab), findsNothing);
    expect(
      tester.getSize(find.byType(KezinAdminPageHeader)).height,
      tester.getSize(find.text('Title')).height,
    );
  });

  testWidgets('narrow with 200 % text: no overflow', (tester) async {
    await pumpPage(
      tester,
      KezinAdminPageHeader(
        title: 'A long title of a page that needs two lines',
        description: 'A description that is long enough to wrap as well.',
        onBack: () {},
        backLabel: 'A very long name of the page this one was opened from',
        navigation: _navigation(),
        actions: [
          _button('Refresh', KezinButtonType.text),
          _button('Export CSV', KezinButtonType.outlined),
          _button('Add', KezinButtonType.primary),
        ],
      ),
      width: 560,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    await pumpPage(
      tester,
      KezinAdminPageHeader(
        title: 'Metrics page',
        onBack: () {},
        navigation: _navigation(),
        actions: [_button('Refresh', KezinButtonType.text)],
      ),
    );
    await expectAccessibilityGuidelines(tester);
  });
}
