import 'dart:convert';

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

/// Pumps [home] in a themed app of [width] × 800 with the given media.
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

void main() {
  usePackageAssets();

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
}
