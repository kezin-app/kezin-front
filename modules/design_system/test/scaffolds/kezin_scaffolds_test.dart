import 'dart:convert';

import 'package:design_system/design_system.dart';
import 'package:design_system/src/scaffolds/internal/kezin_app_bar_back_button.dart';
import 'package:design_system/src/scaffolds/internal/kezin_large_app_bar_layout.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/package_assets.dart';

const _title = 'Активности';
const _longTitle =
    'Очень длинный заголовок страницы, который не помещается в одну строку';

/// Pumps [home] in a Kezin app of [width] × 800 with the given media.
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  double width = 440,
  double textScale = 1,
  double top = 0,
  double bottom = 0,
  double keyboard = 0,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? KezinTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          padding: EdgeInsets.only(
            top: top,
            bottom: keyboard > 0 ? 0 : bottom,
          ),
          viewPadding: EdgeInsets.only(top: top, bottom: bottom),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(
          textDirection: direction,
          child: app ?? const SizedBox.shrink(),
        ),
      ),
      home: home,
    ),
  );
}

ColorScheme _colors(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first).kezinColors;

Widget _action(String label) => KezinIconButton(
  icon: KezinIcons.moreVert,
  semanticLabel: label,
  type: KezinButtonType.text,
  onPressed: () {},
);

Widget _list() => ListView(
  children: [
    for (var i = 0; i < 60; i++) SizedBox(height: 48, child: Text('Row $i')),
  ],
);

Widget _sliverList() => SliverList.list(
  children: [
    for (var i = 0; i < 60; i++) SizedBox(height: 48, child: Text('Row $i')),
  ],
);

Color _barColor(WidgetTester tester, Finder bar) =>
    tester
        .widget<Material>(
          find.descendant(of: bar, matching: find.byType(Material)).first,
        )
        .color ??
    (throw StateError('bar without colour'));

double _opacityOf(WidgetTester tester, Finder text) => tester
    .widget<Opacity>(
      find.ancestor(of: text, matching: find.byType(Opacity)).first,
    )
    .opacity;

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

/// Lets image codecs run outside the fake clock, then rebuilds.
Future<void> _settleImages(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(Durations.short4));
    await tester.pump();
  }
}

Finder _iconButton(String label) => find.byWidgetPredicate(
  (w) => w is KezinIconButton && w.semanticLabel == label,
);

FocusNode? _focusNodeOf(WidgetTester tester, String label) =>
    tester.widget<KezinIconButton>(_iconButton(label)).focusNode;

void _focusButton(WidgetTester tester, String label) =>
    _focusNodeOf(tester, label)?.requestFocus();

bool _buttonHasFocus(WidgetTester tester, String label) =>
    _focusNodeOf(tester, label)?.hasPrimaryFocus ?? false;

/// Focus is on the pagination itself or one of its buttons.
bool _paginationHasFocus(WidgetTester tester) =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<KezinPagination>() !=
    null;

bool _excluded(WidgetTester tester, Finder text) => tester
    .widget<ExcludeSemantics>(
      find.ancestor(of: text, matching: find.byType(ExcludeSemantics)).first,
    )
    .excluding;

void main() {
  usePackageAssets();

  group('KezinAppBar', () {
    testWidgets('52 high under the safe area, title centred', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinAppBar(
            title: _title,
            showBack: true,
            actions: [_action('Добавить'), _action('Ещё')],
          ),
        ),
        top: 34,
      );
      final bar = tester.getRect(find.byType(KezinAppBar));
      expect(bar.height, 34 + KezinSize.appBarCompact);
      expect(tester.getCenter(find.text(_title)).dx, closeTo(220, 0.5));
      expect(tester.getTopLeft(find.bySemanticsLabel('Back')).dx, 4);
      expect(tester.getTopRight(find.bySemanticsLabel('Ещё')).dx, 436);
      expect(
        _barColor(tester, find.byType(KezinAppBar)),
        _colors(tester).surface,
      );
    });

    testWidgets('long title ellipsized at 320, text scale 2', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinAppBar(
            title: _longTitle,
            showBack: true,
            actions: [_action('Добавить'), _action('Ещё')],
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<Text>(find.text(_longTitle)).overflow,
        TextOverflow.ellipsis,
      );
    });

    testWidgets('at most two actions', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinAppBar(
            title: _title,
            actions: [_action('a'), _action('b'), _action('c')],
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('back shows on a pushed route and pops', (tester) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            appBar: const KezinAppBar(title: 'Root'),
            body: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const Scaffold(appBar: KezinAppBar(title: _title)),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      expect(find.byType(KezinAppBarBackButton), findsNothing);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinAppBarBackButton), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(find.text('Root'), findsOneWidget);
    });

    testWidgets('onBack overrides the pop; showBack false hides', (
      tester,
    ) async {
      var calls = 0;
      await _pump(
        tester,
        Scaffold(
          appBar: KezinAppBar(
            title: _title,
            showBack: true,
            onBack: () => calls++,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Back'));
      expect(calls, 1);

      await _pump(
        tester,
        const Scaffold(appBar: KezinAppBar(title: _title, showBack: false)),
      );
      expect(find.byType(KezinAppBarBackButton), findsNothing);
    });

    testWidgets('RTL mirrors the arrow and moves actions left', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinAppBar(
            title: _title,
            showBack: true,
            actions: [_action('Ещё')],
          ),
        ),
        direction: TextDirection.rtl,
      );
      final flip = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(KezinAppBarBackButton),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(flip.transform.storage.first, -1);
      // The flip swaps the corners; the centre stays.
      expect(tester.getCenter(find.byType(KezinIconButton).first).dx, 412);
      expect(tester.getTopLeft(find.bySemanticsLabel('Ещё')).dx, 4);
    });

    testWidgets('turns Surface Container without shadow when scrolled', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: const KezinAppBar(title: _title),
          body: _list(),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(KezinAppBar),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, _colors(tester).surfaceContainer);
      expect(material.elevation, 0);
    });

    testWidgets('sliver: pinned, 52 + safe area', (tester) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              const KezinSliverAppBar(title: _title, showBack: true),
              _sliverList(),
            ],
          ),
        ),
        top: 20,
      );
      expect(
        tester.getSize(find.byType(AppBar)).height,
        20 + KezinSize.appBarCompact,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text(_title)).dy, greaterThan(20));
      expect(find.text(_title).hitTestable(), findsOneWidget);
      expect(
        _barColor(tester, find.byType(KezinSliverAppBar)),
        _colors(tester).surfaceContainer,
      );
    });
  });

  group('KezinLargeAppBar', () {
    testWidgets('72 high, headline title, action 16 from the end', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinLargeAppBar(title: 'Главная', actions: [_action('Ещё')]),
        ),
        top: 34,
      );
      expect(
        tester.getSize(find.byType(KezinLargeAppBar)).height,
        34 + KezinSize.appBarLarge,
      );
      final title = tester.widget<Text>(find.text('Главная').first);
      expect(title.style?.fontSize, KezinTypeScale.headlineLarge.fontSize);
      expect(tester.getTopLeft(find.text('Главная').first).dx, 16);
      final action = tester.getRect(find.bySemanticsLabel('Ещё'));
      expect(action.right, 440 - 16);
      expect(action.top, 34 + 8);
      expect(find.byType(KezinAppBarBackButton), findsNothing);
    });

    testWidgets('text scale 2 and a long title at 320: no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinLargeAppBar(
            title: _longTitle,
            actions: [_action('a'), _action('b')],
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sliver collapses 72 → 52 and swaps the titles', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              KezinSliverLargeAppBar(
                title: 'Главная',
                actions: [_action('Ещё')],
              ),
              _sliverList(),
            ],
          ),
        ),
      );
      final header = find.byType(KezinLargeAppBarLayout);
      expect(tester.getSize(header).height, KezinSize.appBarLarge);
      final titles = find.text('Главная');
      expect(_opacityOf(tester, titles.first), 1);
      expect(_opacityOf(tester, titles.last), 0);
      expect(_excluded(tester, titles.first), isFalse);
      expect(_excluded(tester, titles.last), isTrue);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -15));
      await tester.pump();
      expect(_opacityOf(tester, titles.last), closeTo(0.5, 0.01));

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getSize(header).height, KezinSize.appBarCompact);
      expect(_opacityOf(tester, titles.first), 0);
      expect(_opacityOf(tester, titles.last), 1);
      expect(_excluded(tester, titles.first), isTrue);
      expect(_excluded(tester, titles.last), isFalse);
      expect(tester.getCenter(titles.last).dx, closeTo(220, 0.5));
      expect(tester.getTopRight(find.bySemanticsLabel('Ещё')).dx, 436);
      expect(
        _barColor(tester, header),
        _colors(tester).surfaceContainer,
      );
    });

    testWidgets('sliver with reduced motion switches without a fade', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              const KezinSliverLargeAppBar(title: 'Главная'),
              _sliverList(),
            ],
          ),
        ),
        reduceMotion: true,
      );
      final titles = find.text('Главная');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -15));
      await tester.pump();
      expect(_opacityOf(tester, titles.first), 1);
      expect(_opacityOf(tester, titles.last), 0);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -30));
      await tester.pump();
      expect(_opacityOf(tester, titles.first), 0);
      expect(_opacityOf(tester, titles.last), 1);
    });
  });

  group('KezinModalAppBar', () {
    testWidgets('cancel and confirm at the ends, title centred', (
      tester,
    ) async {
      var saved = 0;
      await _pump(
        tester,
        Scaffold(
          appBar: KezinModalAppBar(
            title: 'Редактирование',
            cancelLabel: 'Отмена',
            onCancel: () {},
            confirmLabel: 'Готово',
            onConfirm: () => saved++,
          ),
        ),
        top: 20,
      );
      expect(
        tester.getSize(find.byType(KezinModalAppBar)).height,
        20 + KezinSize.appBarModal,
      );
      final cancel = tester.getRect(find.byType(KezinButton).first);
      final confirm = tester.getRect(find.byType(KezinButton).last);
      expect(cancel.left, 4);
      expect(confirm.right, 436);
      expect(cancel.top, 24);
      expect(
        tester.getCenter(find.text('Редактирование')).dx,
        closeTo(220, 0.5),
      );
      await tester.tap(find.text('Готово'));
      expect(saved, 1);
    });

    testWidgets('confirm disabled, loading, hidden; cancel pops', (
      tester,
    ) async {
      await _pump(
        tester,
        const Scaffold(
          appBar: KezinModalAppBar(
            title: 'Редактирование',
            cancelLabel: 'Отмена',
            confirmLabel: 'Готово',
          ),
        ),
      );
      expect(
        tester.widget<KezinButton>(find.byType(KezinButton).last).onPressed,
        isNull,
      );

      await _pump(
        tester,
        Scaffold(
          appBar: KezinModalAppBar(
            title: 'Редактирование',
            cancelLabel: 'Отмена',
            confirmLabel: 'Готово',
            onConfirm: () {},
            confirmLoading: true,
          ),
        ),
      );
      expect(
        tester.widget<KezinButton>(find.byType(KezinButton).last).loading,
        isTrue,
      );

      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(
                    appBar: KezinModalAppBar(
                      title: 'Редактирование',
                      cancelLabel: 'Отмена',
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinButton), findsOneWidget);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(find.byType(KezinModalAppBar), findsNothing);
    });

    testWidgets('text scale 2 at 320: no overflow', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinModalAppBar(
            title: _longTitle,
            cancelLabel: 'Отмена',
            confirmLabel: 'Сохранить',
            onConfirm: () {},
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('KezinPageHeader', () {
    testWidgets('search under the bar with 16 sides; without search', (
      tester,
    ) async {
      await _pump(
        tester,
        const Scaffold(
          body: Column(
            children: [
              KezinPageHeader(
                appBar: KezinLargeAppBar(title: 'Главная'),
                search: KezinSearchBar(placeholder: 'Поиск'),
              ),
            ],
          ),
        ),
      );
      final search = tester.getRect(find.byType(KezinSearchBar));
      expect(search.left, 16);
      expect(search.right, 424);
      expect(search.top, KezinSize.appBarLarge);
      expect(
        tester.getSize(find.byType(KezinPageHeader)).height,
        search.bottom + 16,
      );

      await _pump(
        tester,
        const Scaffold(
          body: Column(
            children: [
              KezinPageHeader(appBar: KezinAppBar(title: _title)),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(KezinPageHeader)).height,
        KezinSize.appBarCompact,
      );
    });
  });

  group('KezinBottomActionBar', () {
    const primary = KezinBottomAction(label: 'Продолжить', onPressed: null);

    testWidgets('single: one Primary filling the width', (tester) async {
      await _pump(
        tester,
        const Scaffold(
          bottomNavigationBar: KezinBottomActionBar(primary: primary),
        ),
      );
      final button = tester.getRect(find.byType(KezinButton));
      expect(button.left, 16);
      expect(button.right, 424);
      expect(
        tester.getSize(find.byType(KezinBottomActionBar)).height,
        48 + 24 + 1,
      );
    });

    testWidgets('row: outlined secondary and primary share the width', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        Scaffold(
          bottomNavigationBar: KezinBottomActionBar(
            primary: KezinBottomAction(
              label: 'Сохранить',
              onPressed: () => taps++,
            ),
            secondary: KezinBottomAction(label: 'Назад', onPressed: () {}),
          ),
        ),
      );
      final buttons = tester.widgetList<KezinButton>(find.byType(KezinButton));
      expect(buttons.map((b) => b.type), [
        KezinButtonType.outlined,
        KezinButtonType.primary,
      ]);
      final first = tester.getRect(find.byType(KezinButton).first);
      final last = tester.getRect(find.byType(KezinButton).last);
      expect(first.width, last.width);
      expect(last.left - first.right, 8);
      await tester.tap(find.text('Сохранить'));
      expect(taps, 1);
    });

    testWidgets('stacked: primary above a text secondary', (tester) async {
      await _pump(
        tester,
        Scaffold(
          bottomNavigationBar: KezinBottomActionBar(
            primary: primary,
            secondary: KezinBottomAction(label: 'Позже', onPressed: () {}),
            stacked: true,
          ),
        ),
      );
      final buttons = tester.widgetList<KezinButton>(find.byType(KezinButton));
      expect(buttons.map((b) => b.type), [
        KezinButtonType.primary,
        KezinButtonType.text,
      ]);
      expect(
        tester.getRect(find.byType(KezinButton).last).top -
            tester.getRect(find.byType(KezinButton).first).bottom,
        8,
      );
    });

    testWidgets('keeps the safe area; sits on the keyboard without it', (
      tester,
    ) async {
      const bar = Scaffold(
        bottomNavigationBar: KezinBottomActionBar(primary: primary),
      );
      await _pump(tester, bar, bottom: 34);
      expect(tester.getRect(find.byType(KezinButton)).bottom, 800 - 34 - 12);

      await _pump(tester, bar, bottom: 34, keyboard: 300);
      expect(tester.getRect(find.byType(KezinButton)).bottom, 800 - 300 - 12);
    });

    testWidgets('long labels at 320 and text scale 2: no overflow', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          bottomNavigationBar: KezinBottomActionBar(
            primary: KezinBottomAction(
              label: 'Записаться и отметиться сейчас',
              onPressed: () {},
            ),
            secondary: KezinBottomAction(
              label: 'Отложить решение',
              onPressed: () {},
            ),
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('KezinPhotoUpload', () {
    KezinPhotoUpload upload(
      KezinPhotoUploadStatus status, {
      List<String>? calls,
      bool enabled = true,
      double? progress,
    }) => KezinPhotoUpload(
      label: 'Фотография',
      hint: 'Добавьте фотографию',
      chooseLabel: 'Выбрать',
      requirements: 'JPG, PNG · до 10 МБ',
      status: status,
      filename: 'photo.jpg',
      statusText: 'Статус',
      progress: progress,
      uploadLabel: 'Загрузить',
      removeLabel: 'Удалить',
      cancelLabel: 'Отменить',
      onChoose: () => calls?.add('choose'),
      onUpload: () => calls?.add('upload'),
      onRemove: () => calls?.add('remove'),
      onCancel: () => calls?.add('cancel'),
      enabled: enabled,
    );

    Future<void> pumpUpload(WidgetTester tester, Widget child) => _pump(
      tester,
      Scaffold(body: SingleChildScrollView(child: child)),
      width: 408,
    );

    const buttons = {
      KezinPhotoUploadStatus.empty: ['Выбрать'],
      KezinPhotoUploadStatus.selected: ['Загрузить', 'Удалить'],
      KezinPhotoUploadStatus.uploading: ['Отменить'],
      KezinPhotoUploadStatus.uploaded: ['Удалить'],
      KezinPhotoUploadStatus.error: ['Загрузить', 'Удалить'],
    };

    for (final MapEntry(key: status, value: labels) in buttons.entries) {
      testWidgets('${status.name}: buttons, texts and callbacks', (
        tester,
      ) async {
        final calls = <String>[];
        await pumpUpload(tester, upload(status, calls: calls, progress: 0.5));
        expect(
          tester
              .widgetList<KezinButton>(find.byType(KezinButton))
              .map((b) => b.label),
          labels,
        );
        final empty = status == KezinPhotoUploadStatus.empty;
        expect(
          find.text('Добавьте фотографию'),
          empty ? findsOneWidget : findsNothing,
        );
        expect(find.text('photo.jpg'), empty ? findsNothing : findsOneWidget);
        expect(find.text('Статус'), empty ? findsNothing : findsOneWidget);
        expect(find.text('JPG, PNG · до 10 МБ'), findsOneWidget);
        expect(
          find.byType(KezinProgress),
          status == KezinPhotoUploadStatus.uploading
              ? findsOneWidget
              : findsNothing,
        );
        if (!empty) {
          final color = tester.widget<Text>(find.text('Статус')).style?.color;
          final colors = _colors(tester);
          expect(
            color,
            status == KezinPhotoUploadStatus.error
                ? colors.error
                : colors.onSurfaceVariant,
          );
          // No preview image: the Image icon.
          expect(
            find.byWidgetPredicate(
              (w) => w is KezinIcon && w.icon == KezinIcons.image,
            ),
            findsOneWidget,
          );
        }
        for (final label in labels) {
          await tester.tap(find.text(label));
        }
        expect(calls, [
          for (final label in labels)
            switch (label) {
              'Выбрать' => 'choose',
              'Загрузить' => 'upload',
              'Удалить' => 'remove',
              _ => 'cancel',
            },
        ]);
      });
    }

    testWidgets('uploading progress and live status', (tester) async {
      await pumpUpload(
        tester,
        upload(KezinPhotoUploadStatus.uploading, progress: 0.3),
      );
      expect(
        tester.widget<KezinProgress>(find.byType(KezinProgress)).value,
        0.3,
      );
      expect(
        tester
            .widget<Semantics>(
              find
                  .ancestor(
                    of: find.text('Статус'),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .liveRegion,
        isTrue,
      );
    });

    testWidgets('disabled: content at 38 %, buttons disabled once', (
      tester,
    ) async {
      final calls = <String>[];
      await pumpUpload(
        tester,
        upload(KezinPhotoUploadStatus.selected, calls: calls, enabled: false),
      );
      for (final text in ['Фотография', 'photo.jpg', 'Статус']) {
        expect(_opacityOf(tester, find.text(text)), KezinState.disabledContent);
      }
      for (final button in tester.widgetList<KezinButton>(
        find.byType(KezinButton),
      )) {
        expect(button.onPressed, isNull);
      }
      // No dimming layer above the buttons: their own disabled style only.
      expect(
        find.ancestor(
          of: find.byType(KezinButton).first,
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
      await tester.tap(find.text('Загрузить'), warnIfMissed: false);
      expect(calls, isEmpty);
    });

    testWidgets('progress is named by the field label, not the status', (
      tester,
    ) async {
      await pumpUpload(
        tester,
        upload(KezinPhotoUploadStatus.uploading, progress: 0.3),
      );
      expect(
        tester.widget<KezinProgress>(find.byType(KezinProgress)).semanticLabel,
        'Фотография',
      );
      expect(
        () => KezinPhotoUpload(
          label: 'a',
          hint: 'b',
          chooseLabel: 'c',
          requirements: 'd',
          progress: 1.5,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('preview image is named and covers the box', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpUpload(
        tester,
        KezinPhotoUpload(
          label: 'Фотография',
          hint: 'Добавьте фотографию',
          chooseLabel: 'Выбрать',
          requirements: 'JPG',
          status: KezinPhotoUploadStatus.uploaded,
          preview: MemoryImage(_pixel),
          filename: 'photo.jpg',
        ),
      );
      await _settleImages(tester);
      expect(find.byType(Image), findsOneWidget);
      expect(
        tester.getSize(find.byType(Image)).height,
        KezinSize.photoUploadPreview,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is KezinIcon && w.icon == KezinIcons.image,
        ),
        findsNothing,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('photo.jpg').first),
        isSemantics(label: 'photo.jpg', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('a failing preview falls back to the Image icon', (
      tester,
    ) async {
      await pumpUpload(
        tester,
        KezinPhotoUpload(
          label: 'Фотография',
          hint: 'Добавьте фотографию',
          chooseLabel: 'Выбрать',
          requirements: 'JPG',
          status: KezinPhotoUploadStatus.error,
          preview: MemoryImage(Uint8List.fromList(const [0, 1, 2, 3])),
        ),
      );
      await _settleImages(tester);
      expect(
        find.byWidgetPredicate(
          (w) => w is KezinIcon && w.icon == KezinIcons.image,
        ),
        findsOneWidget,
      );
    });

    testWidgets('fills the width; 408 when unbounded; 320 text scale 2', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: upload(KezinPhotoUploadStatus.empty),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(KezinPhotoUpload)).width,
        KezinSize.scaffoldDefaultWidth,
      );
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: upload(KezinPhotoUploadStatus.error),
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(KezinPhotoUpload)).width, 320);
    });
  });

  group('KezinPagination', () {
    Future<List<int>> pumpPagination(
      WidgetTester tester,
      int index, {
      bool loading = false,
      bool enabled = true,
      TextDirection direction = TextDirection.ltr,
    }) async {
      final calls = <int>[];
      await _pump(
        tester,
        Scaffold(
          body: KezinPagination(
            currentIndex: index,
            pageCount: 12,
            onChanged: calls.add,
            loading: loading,
            enabled: enabled,
          ),
        ),
        width: 408,
        direction: direction,
      );
      return calls;
    }

    KezinIconButton button(WidgetTester tester, String label) =>
        tester.widget<KezinIconButton>(
          find.byWidgetPredicate(
            (w) => w is KezinIconButton && w.semanticLabel == label,
          ),
        );

    testWidgets('first / middle / last', (tester) async {
      var calls = await pumpPagination(tester, 0);
      expect(find.text('Page 1 of 12'), findsOneWidget);
      expect(button(tester, 'Previous page').onPressed, isNull);
      await tester.tap(find.bySemanticsLabel('Next page'));
      expect(calls, [1]);

      calls = await pumpPagination(tester, 5);
      await tester.tap(find.bySemanticsLabel('Previous page'));
      await tester.tap(find.bySemanticsLabel('Next page'));
      expect(calls, [4, 6]);

      await pumpPagination(tester, 11);
      expect(button(tester, 'Next page').onPressed, isNull);
      expect(button(tester, 'Previous page').onPressed, isNotNull);
    });

    testWidgets('loading: both disabled and a progress', (tester) async {
      await pumpPagination(tester, 5, loading: true);
      expect(button(tester, 'Previous page').onPressed, isNull);
      expect(button(tester, 'Next page').onPressed, isNull);
      expect(find.byType(KezinProgress), findsOneWidget);
      expect(tester.getSize(find.byType(KezinProgress)).height, 4);
    });

    testWidgets('disabled: buttons off, label at 38 %, keys ignored', (
      tester,
    ) async {
      final calls = <int>[];
      Future<void> pumpAt({required bool enabled}) => _pump(
        tester,
        Scaffold(
          body: KezinPagination(
            currentIndex: 5,
            pageCount: 12,
            onChanged: calls.add,
            enabled: enabled,
          ),
        ),
        width: 408,
      );
      await pumpAt(enabled: true);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await pumpAt(enabled: false);
      await tester.pump();
      expect(button(tester, 'Next page').onPressed, isNull);
      final color = tester.widget<Text>(find.text('Page 6 of 12')).style?.color;
      expect(color?.a, closeTo(KezinState.disabledContent, 0.01));
      // Focus stayed inside the pagination, which ignores the keys.
      expect(_paginationHasFocus(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(calls, isEmpty);
    });

    testWidgets('keyboard: arrows, End then Home; mirrored in RTL', (
      tester,
    ) async {
      var calls = await pumpPagination(tester, 5);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(calls, [6, 4, 11, 0]);

      calls = await pumpPagination(tester, 5, direction: TextDirection.rtl);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(calls, [6]);
    });

    testWidgets('keys that change nothing are ignored', (tester) async {
      final calls = <int>[];
      final bubbled = <LogicalKeyboardKey>[];
      await _pump(
        tester,
        Scaffold(
          body: Focus(
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) bubbled.add(event.logicalKey);
              return KeyEventResult.ignored;
            },
            child: KezinPagination(
              currentIndex: 0,
              pageCount: 12,
              onChanged: calls.add,
            ),
          ),
        ),
        width: 408,
      );
      _focusButton(tester, 'Next page');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(bubbled, [LogicalKeyboardKey.home, LogicalKeyboardKey.keyA]);
      expect(calls, [11]);
    });

    testWidgets('focus moves to the other button at the last page', (
      tester,
    ) async {
      Future<void> pumpAt(int index, {bool loading = false}) => _pump(
        tester,
        Scaffold(
          body: KezinPagination(
            currentIndex: index,
            pageCount: 12,
            onChanged: (_) {},
            loading: loading,
          ),
        ),
        width: 408,
      );
      await pumpAt(10);
      _focusButton(tester, 'Next page');
      await tester.pump();
      await pumpAt(11);
      await tester.pump();
      expect(_buttonHasFocus(tester, 'Previous page'), isTrue);

      await pumpAt(11, loading: true);
      await tester.pump();
      expect(_paginationHasFocus(tester), isTrue);
    });

    testWidgets('loading: keys ignored', (tester) async {
      final calls = <int>[];
      Future<void> pumpAt({required bool loading}) => _pump(
        tester,
        Scaffold(
          body: KezinPagination(
            currentIndex: 5,
            pageCount: 12,
            onChanged: calls.add,
            loading: loading,
          ),
        ),
        width: 408,
      );
      await pumpAt(loading: false);
      _focusButton(tester, 'Previous page');
      await tester.pump();
      await pumpAt(loading: true);
      await tester.pump();
      expect(_paginationHasFocus(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(calls, isEmpty);
    });

    testWidgets('label is a live region; 408 when unbounded', (tester) async {
      await pumpPagination(tester, 1);
      expect(
        tester
            .widget<Semantics>(
              find
                  .ancestor(
                    of: find.text('Page 2 of 12'),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .liveRegion,
        isTrue,
      );
      await _pump(
        tester,
        Scaffold(
          body: Row(
            children: [
              KezinPagination(currentIndex: 0, pageCount: 3, onChanged: (_) {}),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(KezinPagination)).width,
        KezinSize.scaffoldDefaultWidth,
      );
    });
  });

  group('page transitions and theme', () {
    test('theme: app bar centring, inset, scrolled colour; Kezin builders', () {
      final theme = KezinTheme.light();
      expect(theme.appBarTheme.centerTitle, isTrue);
      expect(theme.appBarTheme.titleSpacing, KezinSpacing.spacing16);
      expect(theme.appBarTheme.toolbarHeight, KezinSize.appBarCompact);
      expect(
        WidgetStateProperty.resolveAs(theme.appBarTheme.backgroundColor, {
          WidgetState.scrolledUnder,
        }),
        theme.colorScheme.surfaceContainer,
      );
      for (final platform in TargetPlatform.values) {
        final builder = theme.pageTransitionsTheme.builders[platform];
        expect(builder, isA<KezinPageTransitionsBuilder>());
        expect(builder?.transitionDuration, KezinMotion.durationEnter);
        expect(builder?.reverseTransitionDuration, KezinMotion.durationExit);
      }
    });

    for (final reduce in [false, true]) {
      testWidgets('push with reduced motion $reduce', (tester) async {
        await _pump(
          tester,
          Builder(
            builder: (context) => Scaffold(
              body: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('next')),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
          reduceMotion: reduce,
        );
        expect(tester.element(find.text('open')).kezinReduceMotion, reduce);
        await tester.tap(find.text('open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        // Midway through the 300 ms transition the new page is either
        // still moving in or, with reduced motion, already in place.
        final page = tester.getRect(
          find.ancestor(of: find.text('next'), matching: find.byType(Scaffold)),
        );
        expect(page.topLeft == Offset.zero, reduce);
        await tester.pumpAndSettle();
        expect(find.text('next'), findsOneWidget);
      });
    }
  });
  group('review fixes: app bars', () {
    testWidgets('full-screen dialog route shows Close and pops', (
      tester,
    ) async {
      await _pump(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  fullscreenDialog: true,
                  builder: (_) => const Scaffold(
                    body: CustomScrollView(
                      slivers: [KezinSliverAppBar(title: _title)],
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<KezinIconButton>(find.byType(KezinIconButton)).icon,
        KezinIcons.close,
      );
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
    });

    for (final sliver in [false, true]) {
      testWidgets('a Scaffold drawer shows Menu (sliver $sliver)', (
        tester,
      ) async {
        await _pump(
          tester,
          Scaffold(
            drawer: const Drawer(child: Text('drawer')),
            appBar: sliver ? null : const KezinAppBar(title: _title),
            body: sliver
                ? const CustomScrollView(
                    slivers: [KezinSliverAppBar(title: _title)],
                  )
                : null,
          ),
        );
        expect(
          tester.widget<KezinIconButton>(find.byType(KezinIconButton)).icon,
          KezinIcons.menu,
        );
        await tester.tap(find.bySemanticsLabel('Open menu'));
        await tester.pumpAndSettle();
        expect(find.text('drawer'), findsOneWidget);
      });
    }

    testWidgets('every bar caps text scale at 1.2', (tester) async {
      Future<void> check(
        PreferredSizeWidget bar,
        String text,
        double line,
      ) async {
        await _pump(tester, Scaffold(appBar: bar), textScale: 2);
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.text(text).first).height,
          closeTo(line * KezinSize.appBarMaxTextScale, 0.5),
        );
      }

      await check(const KezinAppBar(title: _title), _title, 24);
      await check(const KezinLargeAppBar(title: 'Главная'), 'Главная', 40);
      await check(
        const KezinModalAppBar(title: 'Ред', cancelLabel: 'Отмена'),
        'Ред',
        24,
      );
    });

    testWidgets('large and modal titles are headers that name the route', (
      tester,
    ) async {
      Semantics header(String text) => tester.widget<Semantics>(
        find
            .ancestor(
              of: find.text(text).first,
              matching: find.byType(Semantics),
            )
            .first,
      );
      await _pump(
        tester,
        const Scaffold(appBar: KezinLargeAppBar(title: 'Главная')),
      );
      expect(header('Главная').properties.header, isTrue);
      expect(header('Главная').properties.namesRoute, isTrue);
      await _pump(
        tester,
        const Scaffold(
          appBar: KezinModalAppBar(title: 'Ред', cancelLabel: 'Отмена'),
        ),
      );
      expect(header('Ред').properties.header, isTrue);
      expect(header('Ред').properties.namesRoute, isTrue);
    });

    testWidgets('collapsing: exactly one title in semantics at rest', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              const KezinSliverLargeAppBar(title: 'Главная'),
              _sliverList(),
            ],
          ),
        ),
      );
      final titles = find.text('Главная');
      // 5 of 20: large title still visible.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -5));
      await tester.pump();
      expect(_excluded(tester, titles.first), isFalse);
      expect(_excluded(tester, titles.last), isTrue);
      // 15 of 20 (t = 0.75): large faded out, compact half in.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -10));
      await tester.pump();
      expect(_opacityOf(tester, titles.first), 0);
      expect(_excluded(tester, titles.first), isTrue);
      expect(_excluded(tester, titles.last), isFalse);
    });

    testWidgets('modal: long labels ellipsize clear of the title', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinModalAppBar(
            title: 'Ред',
            cancelLabel: 'Отменить все изменения и закрыть',
            confirmLabel: 'Сохранить все изменения сейчас',
            onConfirm: () {},
          ),
        ),
        width: 320,
      );
      expect(tester.takeException(), isNull);
      final title = tester.getRect(find.text('Ред'));
      final cancel = tester.getRect(find.byType(KezinButton).first);
      final confirm = tester.getRect(find.byType(KezinButton).last);
      expect(cancel.width, lessThanOrEqualTo((320 - 8 - 8) / 3 + 0.01));
      expect(cancel.right, lessThanOrEqualTo(title.left));
      expect(confirm.left, greaterThanOrEqualTo(title.right));
    });

    testWidgets('modal: Cancel is disabled while saving', (tester) async {
      await _pump(
        tester,
        Scaffold(
          appBar: KezinModalAppBar(
            title: 'Ред',
            cancelLabel: 'Отмена',
            onCancel: () {},
            confirmLabel: 'Готово',
            onConfirm: () {},
            confirmLoading: true,
          ),
        ),
      );
      expect(
        tester.widget<KezinButton>(find.byType(KezinButton).first).onPressed,
        isNull,
      );
    });

    for (final dark in [false, true]) {
      testWidgets('status bar style under large and modal bars, dark $dark', (
        tester,
      ) async {
        final theme = dark ? KezinTheme.dark() : KezinTheme.light();
        final expected = dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;
        for (final bar in const <PreferredSizeWidget>[
          KezinLargeAppBar(title: 'Главная'),
          KezinModalAppBar(title: 'Ред', cancelLabel: 'Отмена'),
        ]) {
          await _pump(tester, Scaffold(appBar: bar), theme: theme);
          final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find
                .descendant(
                  of: find.byWidget(bar),
                  matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
                )
                .first,
          );
          expect(region.value, expected, reason: '$bar');
        }
      });
    }
  });

  group('review fixes: bottom bar and transitions', () {
    testWidgets('safeArea false drops the bottom inset', (tester) async {
      await _pump(
        tester,
        const Scaffold(
          bottomNavigationBar: KezinBottomActionBar(
            primary: KezinBottomAction(label: 'Продолжить', onPressed: null),
            safeArea: false,
          ),
        ),
        bottom: 34,
      );
      expect(tester.getRect(find.byType(KezinButton)).bottom, 800 - 12);
    });

    test('platform builder is the Material one per platform', () {
      for (final platform in TargetPlatform.values) {
        final expected =
            const PageTransitionsTheme().builders[platform] ??
            const ZoomPageTransitionsBuilder();
        expect(
          KezinPageTransitionsBuilder(
            platform: platform,
          ).platformBuilder.runtimeType,
          expected.runtimeType,
          reason: '$platform',
        );
      }
    });

    for (final reduce in [false, true]) {
      testWidgets('iOS edge swipe pops, reduced motion $reduce', (
        tester,
      ) async {
        await _pump(
          tester,
          Builder(
            builder: (context) => Scaffold(
              body: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('next')),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
          theme: KezinTheme.light().copyWith(platform: TargetPlatform.iOS),
          reduceMotion: reduce,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text('next'), findsOneWidget);
        await tester.dragFrom(const Offset(5, 400), const Offset(400, 0));
        await tester.pumpAndSettle();
        expect(find.text('next'), findsNothing);
        expect(find.text('open'), findsOneWidget);
      });
    }

    testWidgets('delegated transition is skipped under reduced motion', (
      tester,
    ) async {
      final builder = TargetPlatform.values
          .map((platform) => KezinPageTransitionsBuilder(platform: platform))
          .firstWhere((b) => b.platformBuilder.delegatedTransition != null);
      final delegated = builder.delegatedTransition;
      expect(delegated, isNotNull);
      const child = SizedBox(key: Key('child'));
      for (final reduce in [false, true]) {
        Widget? built;
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Builder(
              builder: (context) {
                built = delegated?.call(
                  context,
                  const AlwaysStoppedAnimation(0.5),
                  const AlwaysStoppedAnimation(0.5),
                  false,
                  child,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(identical(built, child), reduce, reason: 'reduce $reduce');
      }
    });
  });
}
