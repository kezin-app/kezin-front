import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/product/internal/kezin_location_picker_layout.dart';

import '../../../../design_system/test/support/package_assets.dart';
import '../../support/product_harness.dart';

const _title = 'Выбрать место';
const _visit = 'Место активности';
const _meet = 'Точка сбора';
const _cancel = 'Отмена';

/// BRQ-04 S7 step 4 «Choose this place».
const _choose = 'Выбрать это место';
const _place = 'Көк-Жайлау';
const _address = 'Алматы, Казахстан';
const _errorTitle = 'Не удалось загрузить места';
const _errorMessage =
    'Нет соединения с интернетом. Введите адрес в поле поиска.';

/// A runtime value, so the const constructor checks run at test time.
String _runtime(String value) => value;

/// The screen's place search.
Widget _search({String? value}) => KezinCombobox<String>(
  label: 'Название или адрес',
  options: [
    if (value != null) KezinSelectOption(value: value, label: value),
  ],
  value: value,
  placeholder: 'Найти место',
);

/// The catalog results under the field.
Widget _results(List<String> log) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (final place in ['Медеу', 'Иле-Алатауский парк'])
      KezinSettingsRow(title: place, onTap: () => log.add('result $place')),
  ],
);

/// The screen's map preview without tiles.
const Widget _map = KezinMapPreview(
  target: KezinMapTarget.both,
  meetLabel: 'Сбор: парковка у Медеу',
  visitLabel: 'Активность: Көк-Жайлау',
);

Widget _picker({
  required bool desktop,
  KezinLocationPickerStatus status = KezinLocationPickerStatus.search,
  KezinLocationPickerTarget target = KezinLocationPickerTarget.visit,
  List<String>? log,
  bool chips = true,
  bool retry = true,
  String? selectedLabel = 'Выбранное место',
  String? selectedAddress = _address,
}) {
  final events = log ?? <String>[];
  final selected = status == KezinLocationPickerStatus.selected;
  final error = status == KezinLocationPickerStatus.error;
  return desktop
      ? KezinDesktopLocationPicker(
          title: _title,
          target: target,
          status: status,
          search: _search(value: selected ? _place : null),
          cancelLabel: _cancel,
          onCancel: () => events.add('cancel'),
          confirmLabel: _choose,
          onConfirm: () => events.add('confirm'),
          visitLabel: _visit,
          meetLabel: _meet,
          onTargetChanged: chips
              ? (value) => events.add('target $value')
              : null,
          results: _results(events),
          selectedLabel: selectedLabel,
          selectedName: selected ? _place : null,
          selectedAddress: selectedAddress,
          map: _map,
          errorTitle: error ? _errorTitle : null,
          errorMessage: error ? _errorMessage : null,
          retryLabel: 'Повторить',
          onRetry: retry ? () => events.add('retry') : null,
        )
      : KezinMobileLocationPicker(
          title: _title,
          target: target,
          status: status,
          search: _search(value: selected ? _place : null),
          cancelLabel: _cancel,
          onCancel: () => events.add('cancel'),
          confirmLabel: _choose,
          onConfirm: () => events.add('confirm'),
          visitLabel: _visit,
          meetLabel: _meet,
          onTargetChanged: chips
              ? (value) => events.add('target $value')
              : null,
          results: _results(events),
          selectedLabel: selectedLabel,
          selectedName: selected ? _place : null,
          selectedAddress: selectedAddress,
          map: _map,
          errorTitle: error ? _errorTitle : null,
          errorMessage: error ? _errorMessage : null,
          retryLabel: 'Повторить',
          onRetry: retry ? () => events.add('retry') : null,
        );
}

final Finder _close = find.byWidgetPredicate(
  (widget) => widget is KezinIconButton && widget.icon == KezinIcons.close,
);

KezinButton _button(WidgetTester tester, String label) =>
    tester.widget<KezinButton>(find.widgetWithText(KezinButton, label));

void main() {
  usePackageAssets();
  final scheme = KezinTheme.light().colorScheme;

  for (final desktop in [false, true]) {
    final kind = desktop ? 'desktop' : 'mobile';
    final width = desktop ? 960.0 : 408.0;

    group('$kind LocationPicker', () {
      testWidgets('search: field, results, map; Choose disabled', (
        tester,
      ) async {
        final log = <String>[];
        await pumpProduct(
          tester,
          _picker(desktop: desktop, log: log),
          width: width,
        );
        expect(find.text(_title), findsOneWidget);
        expect(find.byType(KezinCombobox<String>), findsOneWidget);
        expect(find.text('Медеу'), findsOneWidget);
        expect(find.byType(KezinMapPreview), findsOneWidget);
        expect(find.text(_place), findsNothing);
        expect(_button(tester, _choose).onPressed, isNull);
        await tester.tap(find.text('Медеу'));
        await tester.tap(find.text(_cancel));
        await tester.tap(find.bySemanticsLabel('Закрыть'));
        expect(log, ['result Медеу', 'cancel', 'cancel']);
      });

      testWidgets('selected: place block (live), map, Choose enabled', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final log = <String>[];
        await pumpProduct(
          tester,
          _picker(
            desktop: desktop,
            status: KezinLocationPickerStatus.selected,
            log: log,
          ),
          width: width,
        );
        expect(find.text('Медеу'), findsNothing);
        expect(find.text('Выбранное место'), findsOneWidget);
        expect(find.text(_address), findsOneWidget);
        expect(find.byType(KezinMapPreview), findsOneWidget);
        final block = find.ancestor(
          of: find.text(_address),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && (widget.properties.liveRegion ?? false),
          ),
        );
        expect(block, findsOneWidget);
        expect(
          find.descendant(of: block, matching: find.text(_place)),
          findsOneWidget,
          reason: 'the place name is announced with the block',
        );
        await tester.tap(find.text(_choose));
        expect(log, ['confirm']);
        handle.dispose();
      });

      testWidgets('selected: empty label and address hide like null', (
        tester,
      ) async {
        await pumpProduct(
          tester,
          _picker(
            desktop: desktop,
            status: KezinLocationPickerStatus.selected,
            selectedLabel: '',
            selectedAddress: '',
          ),
          width: width,
        );
        expect(find.text('Выбранное место'), findsNothing);
        expect(find.text(_address), findsNothing);
        expect(
          find.descendant(
            of: find.byType(
              desktop ? KezinDesktopLocationPicker : KezinMobileLocationPicker,
            ),
            matching: find.text(_place),
          ),
          findsWidgets,
        );
      });

      testWidgets('error: state view with Retry instead of results and map', (
        tester,
      ) async {
        final log = <String>[];
        await pumpProduct(
          tester,
          _picker(
            desktop: desktop,
            status: KezinLocationPickerStatus.error,
            log: log,
          ),
          width: width,
        );
        expect(find.byType(KezinStateView), findsOneWidget);
        expect(find.text(_errorTitle), findsOneWidget);
        expect(find.byType(KezinMapPreview), findsNothing);
        expect(find.text('Медеу'), findsNothing);
        expect(find.byType(KezinCombobox<String>), findsOneWidget);
        expect(_button(tester, _choose).onPressed, isNull);
        await tester.tap(find.text('Повторить'));
        expect(log, ['retry']);
        expect(
          find.ancestor(
            of: find.byType(KezinStateView),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  (widget.properties.liveRegion ?? false),
            ),
          ),
          findsOneWidget,
        );
        await pumpProduct(
          tester,
          _picker(
            desktop: desktop,
            status: KezinLocationPickerStatus.error,
            retry: false,
          ),
          width: width,
        );
        expect(find.text('Повторить'), findsNothing);
      });

      testWidgets('target chips: selected announced, the other switches', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final log = <String>[];
        await pumpProduct(
          tester,
          _picker(
            desktop: desktop,
            target: KezinLocationPickerTarget.meet,
            log: log,
          ),
          width: width,
        );
        expect(
          tester.getSemantics(find.text(_meet)),
          isSemantics(
            isSelected: true,
            hasSelectedState: true,
            isInMutuallyExclusiveGroup: true,
          ),
        );
        expect(find.byType(KezinChoiceChip), findsNWidgets(2));
        // A repeated tap on the selected target does nothing.
        await tester.tap(find.text(_meet));
        await tester.tap(find.text(_visit));
        expect(log, ['target KezinLocationPickerTarget.visit']);
        await pumpProduct(
          tester,
          _picker(desktop: desktop, chips: false),
          width: width,
        );
        expect(find.byType(KezinChoiceChip), findsNothing);
        handle.dispose();
      });

      testWidgets('asserts: way out, selected name, error texts', (
        tester,
      ) async {
        expect(
          () => KezinMobileLocationPicker(
            title: _title,
            target: KezinLocationPickerTarget.visit,
            status: KezinLocationPickerStatus.search,
            search: const SizedBox(),
            cancelLabel: _runtime(''),
            onCancel: () {},
            confirmLabel: _choose,
            onConfirm: null,
          ),
          throwsAssertionError,
        );
        expect(
          () => KezinDesktopLocationPicker(
            title: _title,
            target: KezinLocationPickerTarget.visit,
            status: KezinLocationPickerStatus.selected,
            search: const SizedBox(),
            cancelLabel: _cancel,
            onCancel: () {},
            confirmLabel: _choose,
            onConfirm: null,
            selectedName: _runtime(''),
          ),
          throwsAssertionError,
        );
        expect(
          () => KezinMobileLocationPicker(
            title: _title,
            target: KezinLocationPickerTarget.visit,
            status: KezinLocationPickerStatus.error,
            search: const SizedBox(),
            cancelLabel: _cancel,
            onCancel: () {},
            confirmLabel: _choose,
            onConfirm: null,
            errorTitle: _errorTitle,
          ),
          throwsAssertionError,
        );
        expect(
          () => KezinMobileLocationPicker(
            title: _title,
            target: KezinLocationPickerTarget.visit,
            status: KezinLocationPickerStatus.search,
            search: const SizedBox(),
            cancelLabel: _cancel,
            onCancel: () {},
            confirmLabel: _choose,
            onConfirm: null,
            onTargetChanged: (_) {},
            visitLabel: _visit,
          ),
          throwsAssertionError,
        );
      });

      testWidgets('bounded height: actions fixed at the bottom', (
        tester,
      ) async {
        await pumpProduct(
          tester,
          SizedBox(height: 400, child: _picker(desktop: desktop)),
          width: width,
        );
        expect(tester.takeException(), isNull);
        final box = tester.getRect(
          find.byType(
            desktop ? KezinDesktopLocationPicker : KezinMobileLocationPicker,
          ),
        );
        final cancel = tester.getRect(
          find.widgetWithText(KezinButton, _cancel),
        );
        final choose = tester.getRect(
          find.widgetWithText(KezinButton, _choose),
        );
        final padding = desktop ? 24.0 : 16.0;
        expect(choose.bottom, closeTo(box.bottom - padding, 1));
        if (desktop) {
          expect(choose.left, closeTo(cancel.right + 12, 1));
        } else {
          expect(choose.top, closeTo(cancel.bottom + 12, 1));
        }
      });

      testWidgets('RTL mirrors; 320 × 2 does not overflow', (tester) async {
        await pumpProduct(
          tester,
          _picker(desktop: desktop),
          width: width,
          direction: TextDirection.rtl,
        );
        expect(tester.takeException(), isNull);
        final box = tester.getRect(
          find.byType(
            desktop ? KezinDesktopLocationPicker : KezinMobileLocationPicker,
          ),
        );
        final padding = desktop ? 24.0 : 16.0;
        expect(
          tester.getRect(_close).left,
          closeTo(box.left + padding, 1),
        );
        await pumpProduct(
          tester,
          _picker(desktop: desktop, status: KezinLocationPickerStatus.selected),
          width: 320,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('desktop: Surface, Corner/Extra-large, search column beside '
      'the map from 664 of content; stacks below; unbounded 960', (
    tester,
  ) async {
    await pumpProduct(tester, _picker(desktop: true), width: 960);
    final material = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(KezinDesktopLocationPicker),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, scheme.surface);
    expect(material.shape, KezinShape.shapeExtraLarge);
    final field = tester.getRect(find.byType(KezinCombobox<String>));
    final map = tester.getRect(find.byType(KezinMapPreview));
    expect(field.width, KezinSize.locationPickerSearchWidth);
    expect(map.left, closeTo(field.right + 24, 1));
    expect(map.top, closeTo(field.top, 1));
    // 664 of content (712 with the padding): the map is as wide as the
    // search column.
    await pumpProduct(tester, _picker(desktop: true), width: 712);
    expect(
      tester.getSize(find.byType(KezinMapPreview)).width,
      KezinSize.locationPickerSearchWidth,
    );
    await pumpProduct(tester, _picker(desktop: true), width: 711);
    final stackedField = tester.getRect(find.byType(KezinCombobox<String>));
    final stackedMap = tester.getRect(find.byType(KezinMapPreview));
    expect(stackedMap.top, greaterThan(stackedField.bottom));
    await pumpProduct(tester, _picker(desktop: true), width: null);
    expect(tester.getSize(find.byType(KezinDesktopLocationPicker)).width, 960);
  });

  testWidgets('mobile: Surface fill, padding 16, title title/large', (
    tester,
  ) async {
    await pumpProduct(tester, _picker(desktop: false));
    final fill = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(KezinMobileLocationPicker),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(fill.color, scheme.surface);
    final box = tester.getRect(find.byType(KezinMobileLocationPicker));
    expect(tester.getRect(find.text(_title)).left, closeTo(box.left + 16, 1));
  });

  productGoldens(
    'mobile_location_picker',
    () => _picker(desktop: false, status: KezinLocationPickerStatus.selected),
  );
  productGoldens(
    'mobile_location_picker_error',
    () => _picker(desktop: false, status: KezinLocationPickerStatus.error),
  );
  productGoldens(
    'desktop_location_picker',
    () => _picker(desktop: true),
    width: 960,
  );
  productGoldens(
    'desktop_location_picker_selected',
    () => _picker(desktop: true, status: KezinLocationPickerStatus.selected),
    width: 960,
  );
  productGoldens(
    'desktop_location_picker_error',
    () => _picker(desktop: true, status: KezinLocationPickerStatus.error),
    width: 960,
  );

  testWidgets('release fallbacks: an empty name or empty error texts hide '
      'their block', (tester) async {
    Widget layout(KezinLocationPickerStatus status) =>
        KezinLocationPickerLayout(
          desktop: false,
          title: _title,
          target: KezinLocationPickerTarget.visit,
          status: status,
          search: _search(),
          cancelLabel: _cancel,
          onCancel: () {},
          confirmLabel: _choose,
          onConfirm: () {},
          visitLabel: null,
          meetLabel: null,
          onTargetChanged: null,
          results: null,
          selectedLabel: 'Выбранное место',
          selectedName: '',
          selectedAddress: _address,
          map: null,
          errorTitle: '',
          errorMessage: '',
          retryLabel: 'Повторить',
          onRetry: () {},
        );
    await pumpProduct(tester, layout(KezinLocationPickerStatus.selected));
    expect(tester.takeException(), isNull);
    expect(find.text('Выбранное место'), findsNothing);
    expect(find.text(_address), findsNothing);
    await pumpProduct(tester, layout(KezinLocationPickerStatus.error));
    expect(find.byType(KezinStateView), findsNothing);
    expect(find.text('Повторить'), findsNothing);
  });
}
