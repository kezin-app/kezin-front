import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/desktop/desktop_folder.dart';
import 'package:kezin_widgetbook/src/components/desktop/desktop_layout_use_cases.dart';
import 'package:kezin_widgetbook/src/kezin_widgetbook.dart';
import 'package:material_ui/material_ui.dart';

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

  String path(String component, String useCase) =>
      '/?path=${[
        KezinWidgetbook.componentsFolder,
        DesktopFolder.name,
        component,
        useCase,
      ].join('/').replaceAll(' ', '-').toLowerCase()}';

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('the scaffold families have their Figma variants', () {
    final components = {
      for (final component in DesktopLayoutUseCases.components())
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(components.keys, DesktopLayoutUseCases.families);
    expect(components['FileUpload'], DesktopLayoutUseCases.fileVariants.keys);
    expect(
      components['PhotoUpload'],
      ['Empty', 'Selected', 'Uploading', 'Uploaded', 'Error'],
    );
    expect(components['PageLayout'], DesktopLayoutUseCases.pageVariants.keys);
    expect(components['SplitPane'], DesktopLayoutUseCases.splitVariants.keys);
    expect(
      components['ResizablePanel'],
      DesktopLayoutUseCases.panelVariants.keys,
    );
    expect(
      DesktopFolder.folder().children?.map((child) => child.name),
      DesktopFolder.families,
    );
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final MapEntry(key: name, value: (status, dragOver))
        in DesktopLayoutUseCases.fileVariants.entries) {
      await pumpCatalogue(tester, path('FileUpload', name));
      final upload = first<KezinFileUpload>(tester);
      expect(upload.status, status, reason: name);
      expect(upload.dragOver, dragOver, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: status)
        in DesktopLayoutUseCases.photoVariants.entries) {
      await pumpCatalogue(tester, path('PhotoUpload', name));
      expect(first<KezinDesktopPhotoUpload>(tester).status, status);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: container)
        in DesktopLayoutUseCases.pageVariants.entries) {
      await pumpCatalogue(tester, path('PageLayout', name));
      expect(tester.takeException(), isNull, reason: name);
      expect(first<KezinPageLayout>(tester).container, container);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: ratio)
        in DesktopLayoutUseCases.splitVariants.entries) {
      await pumpCatalogue(tester, path('SplitPane', name));
      expect(tester.takeException(), isNull, reason: name);
      expect(first<KezinSplitPane>(tester).ratio, ratio);
      expect(find.byType(KezinResizablePanel), findsNWidgets(2));
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final MapEntry(key: name, value: (expanded, edge))
        in DesktopLayoutUseCases.panelVariants.entries) {
      await pumpCatalogue(tester, path('ResizablePanel', name));
      final panel = first<KezinResizablePanel>(tester);
      expect(panel.expanded, expanded, reason: name);
      expect(panel.resizeEdge, edge, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('the panel use case toggles its expansion', (tester) async {
    await pumpCatalogue(tester, path('ResizablePanel', 'Expanded'));
    await tester.tap(find.text(DesktopLayoutUseCases.panelTitle));
    await tester.pumpAndSettle();
    expect(first<KezinResizablePanel>(tester).expanded, isFalse);
    expect(find.text(DesktopLayoutUseCases.panelContent), findsNothing);
  });
}
