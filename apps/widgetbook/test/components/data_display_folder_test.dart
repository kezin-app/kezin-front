import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/data_display/data_display_folder.dart';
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

  /// The family components with the widget type each use case shows.
  const families = {
    'Avatar': KezinAvatar,
    'AvatarStack': KezinAvatarStack,
    'Badge': KezinBadge,
    'StatusLabel': KezinStatusLabel,
    'ListItem': KezinListItem,
    'ListItem/Settings': KezinSettingsRow,
    'ListAction': KezinListAction,
    'ListGroup': KezinListGroup,
    'ListView': KezinListView,
    'ListFooter': KezinListFooter,
  };

  List<WidgetbookComponent> components() => [
    ...?DataDisplayFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every data-display family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(DataDisplayFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Avatar'], ['Image', 'Initials', 'Placeholder']);
    expect(useCases['AvatarStack'], ['Three', 'Five']);
    expect(useCases['Badge'], ['Dot', 'Count']);
    expect(useCases['StatusLabel'], [
      'Neutral',
      'Info',
      'Success',
      'Warning',
      'Error',
    ]);
    expect(useCases['ListItem'], ['Unselected', 'Selected']);
    expect(useCases['ListItem/Settings'], [
      'Chevron',
      'Switch',
      'Check',
      'None',
    ]);
    expect(useCases['ListAction'], ['Primary', 'Destructive']);
    expect(useCases['ListGroup'], ['Default']);
    expect(useCases['ListView'], ['Default']);
    expect(useCases['ListFooter'], ['Load More', 'Loading', 'Error', 'End']);
  });

  /// Checks that each use case renders its Figma variant.
  final variants = <String, void Function(WidgetTester, String)>{
    'Avatar/Image': (tester, reason) =>
        expect(first<KezinAvatar>(tester).image, isNotNull, reason: reason),
    'Avatar/Placeholder': (tester, reason) =>
        expect(first<KezinAvatar>(tester).name, isNull, reason: reason),
    for (final MapEntry(key: name, value: visible)
        in DataDisplayFolder.stackVariants.entries)
      'AvatarStack/$name': (tester, reason) => expect(
        first<KezinAvatarStack>(tester).visible,
        visible,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: type)
        in DataDisplayFolder.badgeVariants.entries)
      'Badge/$name': (tester, reason) =>
          expect(first<KezinBadge>(tester).type, type, reason: reason),
    for (final MapEntry(key: name, value: (tone, _))
        in DataDisplayFolder.statusVariants.entries)
      'StatusLabel/$name': (tester, reason) =>
          expect(first<KezinStatusLabel>(tester).tone, tone, reason: reason),
    for (final MapEntry(key: name, value: selected)
        in DataDisplayFolder.selectionVariants.entries)
      'ListItem/$name': (tester, reason) => expect(
        first<KezinListItem>(tester).selected,
        selected,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: accessory)
        in DataDisplayFolder.accessoryVariants.entries)
      'ListItem/Settings/$name': (tester, reason) => expect(
        first<KezinSettingsRow>(tester).accessory,
        accessory,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: tone)
        in DataDisplayFolder.actionVariants.entries)
      'ListAction/$name': (tester, reason) =>
          expect(first<KezinListAction>(tester).tone, tone, reason: reason),
    for (final MapEntry(key: name, value: status)
        in DataDisplayFolder.footerVariants.entries)
      'ListFooter/$name': (tester, reason) => expect(
        first<KezinListFooter>(tester).status,
        status,
        reason: reason,
      ),
  };

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = [
          KezinWidgetbook.componentsFolder,
          DataDisplayFolder.name,
          component.name,
          useCase.name,
        ].join('/').replaceAll(' ', '-').toLowerCase();
        await pumpCatalogue(tester, '/?path=$path');

        expect(tester.takeException(), isNull, reason: path);
        expect(
          find.byType(families[component.name] ?? Never),
          findsWidgets,
          reason: path,
        );
        expect(
          tester.widget<ActionStage>(find.byType(ActionStage)).width,
          KezinSize.referenceWidthMobile,
          reason: path,
        );
        variants['${component.name}/${useCase.name}']?.call(tester, path);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });
}
