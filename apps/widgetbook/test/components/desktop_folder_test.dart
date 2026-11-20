import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/desktop/desktop_folder.dart';
import 'package:kezin_widgetbook/src/kezin_widgetbook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(KezinWidgetbook(initialRoute: initialRoute));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Type family(String component) => switch (component) {
    'Table' => KezinTable<DesktopSampleRow>,
    'TableHeader' => KezinTableHeader,
    'FileUpload' => KezinFileUpload,
    'PhotoUpload' => KezinDesktopPhotoUpload,
    'PageLayout' => KezinPageLayout,
    'SplitPane' => KezinSplitPane,
    'ResizablePanel' => KezinResizablePanel,
    'NavigationRail' => KezinNavigationRail,
    _ => KezinDesktopPagination,
  };

  List<WidgetbookComponent> components() => [
    ...?DesktopFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => [
    KezinWidgetbook.componentsFolder,
    DesktopFolder.name,
    component,
    useCase,
  ].join('/').replaceAll(' ', '-').toLowerCase();

  test('every desktop family has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), DesktopFolder.families);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Table'], DesktopFolder.tableVariants.keys);
    expect(useCases['TableHeader'], DesktopFolder.headerVariants);
    expect(useCases['Pagination'], DesktopFolder.paginationVariants.keys);
    expect(useCases['NavigationRail'], DesktopFolder.railVariants.keys);
  });

  testWidgets('rail variants map to Alignment and react to taps', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: alignment)
        in DesktopFolder.railVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('NavigationRail', name)}');
      final rail = first<KezinNavigationRail>(tester);
      expect(rail.alignment, alignment, reason: name);
      expect(rail.destinations, hasLength(4), reason: name);
      expect(rail.fabLabel, DesktopFolder.railFabLabel, reason: name);
      expect(rail.onMenuPressed, isNotNull, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(tester, '/?path=${path('NavigationRail', 'Top')}');
    await tester.tap(find.text('Профиль'));
    await tester.pump();
    expect(first<KezinNavigationRail>(tester).selectedIndex, 3);
  });

  test('range and page count follow the page size', () {
    expect(DesktopFolder.pagesFor(4), 12);
    expect(DesktopFolder.pagesFor(100), 1);
    expect(DesktopFolder.range(0, 100), '1–48 из 48');
    expect(DesktopFolder.range(11, 25), '48–48 из 48');
    expect(DesktopFolder.selectedLabel(2), 'Выбрано: 2');
  });

  testWidgets('a larger page size resets the page', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('Pagination', 'Last')}');
    await tester.tap(
      find.descendant(
        of: find.byType(KezinDesktopPagination),
        matching: find.text('4'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('100').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final pagination = first<KezinDesktopPagination>(tester);
    expect(pagination.pageCount, 1);
    expect(pagination.currentIndex, 0);
  });

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final route = path(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$route');
        expect(tester.takeException(), isNull, reason: route);
        expect(
          find.byType(family(component.name)),
          findsWidgets,
          reason: route,
        );
        expect(find.byType(ActionStage), findsOneWidget, reason: route);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: (loading, error, empty, some))
        in DesktopFolder.tableVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('Table', name)}');
      final table = first<KezinTable<DesktopSampleRow>>(tester);
      expect(table.loading, loading, reason: name);
      expect(table.error != null, error, reason: name);
      expect(table.rows.isEmpty, empty, reason: name);
      expect(table.selected?.isNotEmpty, some, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: (index, loading))
        in DesktopFolder.paginationVariants.entries) {
      await pumpCatalogue(tester, '/?path=${path('Pagination', name)}');
      final pagination = first<KezinDesktopPagination>(tester);
      expect(pagination.currentIndex, index, reason: name);
      expect(pagination.loading, loading, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('table selection and pagination react to taps', (tester) async {
    await pumpCatalogue(tester, '/?path=${path('Table', 'Data')}');
    await tester.tap(find.bySemanticsLabel('Select all rows'));
    await tester.pump();
    expect(
      first<KezinTable<DesktopSampleRow>>(tester).selected,
      hasLength(DesktopFolder.rows.length),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(KezinDesktopPagination),
        matching: find.text('2'),
      ),
    );
    await tester.pump();
    expect(first<KezinDesktopPagination>(tester).currentIndex, 1);
  });
}
