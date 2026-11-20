import 'package:flutter_test/flutter_test.dart';
import 'package:kezin_widgetbook/src/components/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/components/product/product_folder.dart';
import 'package:kezin_widgetbook/src/kezin_widgetbook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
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

  const families = {
    'ParticipantRow': KezinParticipantRow,
    'RequestRow': KezinRequestRow,
    'ReliabilityCard': KezinReliabilityCard,
    'ProfileStats': KezinProfileStats,
    'ProfileHeader': KezinProfileHeader,
    'AttendanceSummary': KezinAttendanceSummary,
  };

  List<WidgetbookComponent> components() => [
    ...?ProductFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  String path(String component, String useCase) => [
    KezinWidgetbook.componentsFolder,
    ProductFolder.name,
    component,
    useCase,
  ].join('/').replaceAll(' ', '-').toLowerCase();

  test('every product family has its Figma variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(ProductFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['ParticipantRow'], hasLength(7));
    expect(useCases['RequestRow'], hasLength(5));
    expect(useCases['ReliabilityCard'], ['Normal', 'Restricted']);
    expect(useCases['ProfileStats'], ['Shown', 'Pending']);
    expect(useCases['ProfileHeader'], ['Other', 'Own']);
    expect(useCases['AttendanceSummary'], ['Default']);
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
          find.byType(families[component.name] ?? Widget),
          findsOneWidget,
          reason: route,
        );
        expect(find.byType(ActionStage), findsOneWidget, reason: route);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('variants map to the component properties', (tester) async {
    for (final role in KezinParticipantRole.values) {
      final name = role.name[0].toUpperCase() + role.name.substring(1);
      await pumpCatalogue(tester, '/?path=${path('ParticipantRow', name)}');
      expect(first<KezinParticipantRow>(tester).role, role, reason: name);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await pumpCatalogue(
      tester,
      '/?path=${path('ReliabilityCard', 'Restricted')}',
    );
    expect(
      first<KezinReliabilityCard>(tester).state,
      KezinReliabilityState.restricted,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpCatalogue(tester, '/?path=${path('ProfileHeader', 'Own')}');
    expect(first<KezinProfileHeader>(tester).view, KezinProfileView.own);
  });

  testWidgets('the attendance checkbox reacts to taps', (tester) async {
    await pumpCatalogue(
      tester,
      '/?path=${path('ParticipantRow', 'Attendance')}',
    );
    expect(first<KezinParticipantRow>(tester).attended, isFalse);
    first<KezinParticipantRow>(tester).onAttendedChanged?.call(true);
    await tester.pump();
    expect(first<KezinParticipantRow>(tester).attended, isTrue);
  });
}
