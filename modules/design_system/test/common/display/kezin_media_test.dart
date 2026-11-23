import 'dart:convert';

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/actions/internal/kezin_action_spinner.dart';
import 'package:design_system/src/common/display/internal/kezin_gallery_placeholder.dart';
import 'package:design_system/src/common/display/internal/kezin_gallery_tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

/// A valid 1 × 1 PNG.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

/// Bytes no codec can decode: the provider fails.
final _broken = Uint8List.fromList(const [0, 1, 2, 3]);

/// Lays the component out at the top-start of a box [width] wide.
Widget Function(Widget) _at(double width, {bool reduceMotion = false}) =>
    (child) => Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: reduceMotion),
        child: SingleChildScrollView(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );

/// Lets image codecs run outside the fake clock, then rebuilds.
Future<void> _settleImages(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(Durations.short4));
    await tester.pump();
  }
}

/// Lets a page move finish; the spinners of decoding photos never settle.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

List<KezinGalleryImage> _photos(int count) => [
  for (var i = 0; i < count; i++)
    KezinGalleryImage(
      image: MemoryImage(Uint8List.fromList(_pixel)),
      alt: 'Фото $i',
    ),
];

void main() {
  group('KezinImage', () {
    for (final (ratio, value) in [
      (KezinImageRatio.square, 1.0),
      (KezinImageRatio.fourThree, 4 / 3),
      (KezinImageRatio.sixteenNine, 16 / 9),
      (KezinImageRatio.threeTwo, 3 / 2),
    ]) {
      for (final width in [320.0, 560.0]) {
        testWidgets('${ratio.name} at $width is width ÷ ratio high', (
          tester,
        ) async {
          await pumpAction(
            tester,
            KezinImage(ratio: ratio),
            width: 600,
            layout: _at(width),
          );
          final size = tester.getSize(find.byType(KezinImage));
          expect(size.width, width);
          expect(size.height, closeTo(width / value, 0.01));
        });
      }
    }

    testWidgets('clips to Corner/Medium on Surface Container High', (
      tester,
    ) async {
      await pumpAction(tester, const KezinImage(), layout: _at(320));
      final clip = tester.widget<ClipPath>(
        find.descendant(
          of: find.byType(KezinImage),
          matching: find.byType(ClipPath),
        ),
      );
      expect(
        (clip.clipper as ShapeBorderClipper?)?.shape,
        KezinShape.shapeMedium,
      );
      final box = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(KezinImage),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(
        box.color,
        tester
            .element(find.byType(KezinImage))
            .kezinColors
            .surfaceContainerHigh,
      );
    });

    testWidgets('no image is Empty: the Image icon, announced as text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const KezinImage(alt: 'Обложка'),
        layout: _at(320),
      );
      expect(
        tester.widget<KezinIcon>(find.byType(KezinIcon)).icon,
        KezinIcons.image,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Обложка')),
        matchesSemantics(label: 'Обложка', value: 'No image', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('a loading provider shows the spinner, announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinImage(
          image: MemoryImage(Uint8List.fromList(_pixel)),
          alt: 'Обложка',
        ),
        layout: _at(320),
      );
      expect(find.byType(KezinActionSpinner), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Обложка')),
        matchesSemantics(label: 'Обложка', value: 'Loading', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('the spinner is static under reduced motion', (tester) async {
      await pumpAction(
        tester,
        KezinImage(image: MemoryImage(Uint8List.fromList(_pixel))),
        layout: _at(320, reduceMotion: true),
      );
      expect(
        tester
            .widget<KezinActionSpinner>(find.byType(KezinActionSpinner))
            .value,
        isNotNull,
      );
    });

    testWidgets('a loaded provider covers the box', (tester) async {
      final image = MemoryImage(Uint8List.fromList(_pixel));
      await pumpAction(
        tester,
        KezinImage(image: image, ratio: KezinImageRatio.sixteenNine),
        layout: _at(320),
      );
      await tester.runAsync(
        () => precacheImage(image, tester.element(find.byType(KezinImage))),
      );
      await _settleImages(tester);
      expect(find.byType(KezinActionSpinner), findsNothing);
      final raw = tester.widget<RawImage>(find.byType(RawImage));
      expect(raw.image, isNotNull);
      expect(raw.fit, BoxFit.cover);
      expect(tester.getSize(find.byType(RawImage)), const Size(320, 180));
    });

    testWidgets('a failing provider shows the error icon and message', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinImage(
          image: MemoryImage(_broken),
          alt: 'Обложка',
          errorMessage: 'Не удалось загрузить',
        ),
        layout: _at(320),
      );
      await _settleImages(tester);
      expect(
        tester.widget<KezinIcon>(find.byType(KezinIcon)).icon,
        KezinIcons.error,
      );
      expect(find.text('Не удалось загрузить'), findsOneWidget);
      final text = tester.widget<Text>(find.text('Не удалось загрузить'));
      expect(text.maxLines, 2);
      expect(text.textAlign, TextAlign.center);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Обложка')),
        matchesSemantics(
          label: 'Обложка',
          value: 'Не удалось загрузить',
          isImage: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('without alt the image is hidden from semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        Column(
          children: [
            const Text('Подпись'),
            KezinImage(image: MemoryImage(Uint8List.fromList(_pixel))),
          ],
        ),
        layout: _at(320),
      );
      expect(
        find.bySemanticsLabel(RegExp('Loading|No image|Обложка')),
        findsNothing,
      );
      handle.dispose();
    });

    testWidgets('without alt, Error and Empty texts are still read', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(tester, const KezinImage(), layout: _at(320));
      expect(
        tester.getSemantics(find.bySemanticsLabel('No image')),
        matchesSemantics(label: 'No image'),
      );
      await pumpAction(
        tester,
        KezinImage(image: MemoryImage(Uint8List.fromList(_broken))),
        layout: _at(320),
      );
      await _settleImages(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel("Couldn't load image")),
        matchesSemantics(label: "Couldn't load image"),
      );
      expect(find.bySemanticsLabel(RegExp('Обложка')), findsNothing);
      handle.dispose();
    });

    testWidgets('Error without a message shows the default text', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinImage(image: MemoryImage(Uint8List.fromList(_broken))),
        layout: _at(320),
        locale: const Locale('ru'),
      );
      await _settleImages(tester);
      expect(find.text('Не удалось загрузить'), findsOneWidget);
    });

    testWidgets('a short box keeps the icon and drops the message', (
      tester,
    ) async {
      for (final textScale in [1.0, 2.0]) {
        await pumpAction(
          tester,
          KezinImage(
            image: MemoryImage(Uint8List.fromList(_broken)),
            ratio: KezinImageRatio.sixteenNine,
            errorMessage: longLabel,
          ),
          textScale: textScale,
          layout: _at(120),
        );
        await _settleImages(tester);
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(KezinImage)).height, 67.5);
        expect(find.byType(KezinIcon), findsOneWidget);
      }
      // 16:9 at 120 is 67.5 high: the icon, the gap and one 32 dp line
      // fit at x2; at x1 two 16 dp lines fit.
      await pumpAction(
        tester,
        KezinImage(
          image: MemoryImage(Uint8List.fromList(_broken)),
          ratio: KezinImageRatio.sixteenNine,
          errorMessage: longLabel,
        ),
        layout: _at(60),
      );
      await _settleImages(tester);
      expect(tester.takeException(), isNull);
      // 60 × 33.75: no room for a line, the icon alone.
      expect(find.text(longLabel), findsNothing);
      expect(find.byType(KezinIcon), findsOneWidget);
    });

    testWidgets('no overflow at 320 and 1440 with text scale 2', (
      tester,
    ) async {
      for (final width in [320.0, 1440.0]) {
        await pumpAction(
          tester,
          KezinImage(
            image: MemoryImage(_broken),
            ratio: KezinImageRatio.sixteenNine,
            errorMessage: longLabel,
          ),
          width: width,
          textScale: 2,
          layout: _at(width),
        );
        await _settleImages(tester);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('KezinGallery grid', () {
    for (var count = 1; count <= 5; count++) {
      testWidgets('$count photos in rows of two, gap 12', (tester) async {
        await pumpAction(
          tester,
          KezinGallery(images: _photos(count)),
          width: 600,
          layout: _at(560),
        );
        final tiles = find.byType(KezinGalleryTile);
        expect(tiles, findsNWidgets(count));
        for (var i = 0; i < count; i++) {
          final rect = tester.getRect(tiles.at(i));
          expect(rect.width, (560 - 12) / 2);
          expect(rect.height, KezinSize.galleryGridTile);
          expect(rect.left, i.isEven ? 0 : (560 - 12) / 2 + 12);
          expect(rect.top, (i ~/ 2) * (KezinSize.galleryGridTile + 12));
        }
        final clip = tester.widget<ClipPath>(
          find.descendant(of: tiles.first, matching: find.byType(ClipPath)),
        );
        expect(
          (clip.clipper as ShapeBorderClipper?)?.shape,
          KezinShape.shapeLarge,
        );
        expect(
          tester.getSize(find.byType(KezinGallery)).height,
          (count + 1) ~/ 2 * KezinSize.galleryGridTile + (count - 1) ~/ 2 * 12,
        );
      });
    }

    testWidgets('a tappable photo without alt is named by its position', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinGallery(
          images: [
            for (var i = 0; i < 3; i++)
              KezinGalleryImage(image: MemoryImage(Uint8List.fromList(_pixel))),
          ],
          onImageTap: (_) {},
        ),
        layout: _at(440),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('2 of 3')),
        matchesSemantics(
          label: '2 of 3',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('photos report taps and open nothing', (tester) async {
      final taps = <int>[];
      await pumpAction(
        tester,
        KezinGallery(images: _photos(3), onImageTap: taps.add),
        layout: _at(440),
      );
      await tester.tap(find.byType(KezinGalleryTile).at(2));
      await tester.tap(find.byType(KezinGalleryTile).at(0));
      expect(taps, [2, 0]);
      expect(find.byType(Dialog), findsNothing);
    });
  });

  group('KezinGallery carousel', () {
    Finder counter(String text) => find.text(text);

    testWidgets('swipe moves one photo and the counter follows', (
      tester,
    ) async {
      final pages = <int>[];
      await pumpAction(
        tester,
        KezinGallery(
          images: _photos(4),
          layout: KezinGalleryLayout.carousel,
          onPageChanged: pages.add,
        ),
        layout: _at(440),
      );
      expect(counter('1 of 4'), findsOneWidget);
      expect(
        tester.getSize(find.byType(PageView)).height,
        KezinSize.galleryCarouselImage,
      );
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await _settle(tester);
      expect(counter('2 of 4'), findsOneWidget);
      expect(pages, [1]);
    });

    testWidgets('the arrows and the arrow keys move one photo', (
      tester,
    ) async {
      await pumpAction(
        tester,
        KezinGallery(images: _photos(3), layout: KezinGalleryLayout.carousel),
        layout: _at(440),
      );
      // The back arrow is disabled on the first photo.
      expect(
        tester
            .widgetList<KezinIconButton>(find.byType(KezinIconButton))
            .firstWhere((button) => button.icon == KezinIcons.arrowBack)
            .onPressed,
        isNull,
      );
      await tester.tap(find.bySemanticsLabel('Next image'));
      await _settle(tester);
      expect(counter('2 of 3'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settle(tester);
      expect(counter('3 of 3'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await _settle(tester);
      expect(counter('2 of 3'), findsOneWidget);
    });

    testWidgets('two quick arrow presses move two photos', (tester) async {
      await pumpAction(
        tester,
        KezinGallery(images: _photos(4), layout: KezinGalleryLayout.carousel),
        layout: _at(440),
      );
      await tester.tap(find.bySemanticsLabel('Next image'));
      await tester.pump(KezinMotion.durationMedium ~/ 3);
      await tester.tap(find.bySemanticsLabel('Next image'));
      await _settle(tester);
      expect(counter('3 of 4'), findsOneWidget);
    });

    testWidgets('arrow keys at the ends reach the ancestors', (tester) async {
      final outer = <LogicalKeyboardKey>[];
      await pumpAction(
        tester,
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) outer.add(event.logicalKey);
            return KeyEventResult.handled;
          },
          child: KezinGallery(
            images: _photos(2),
            layout: KezinGalleryLayout.carousel,
          ),
        ),
        layout: _at(440),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await _settle(tester);
      expect(outer, [LogicalKeyboardKey.arrowLeft]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settle(tester);
      expect(counter('2 of 2'), findsOneWidget);
      expect(outer, [LogicalKeyboardKey.arrowLeft]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settle(tester);
      expect(outer, [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
      ]);
    });

    testWidgets('in RTL the keys and arrows are mirrored', (tester) async {
      await pumpAction(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: KezinGallery(
            images: _photos(3),
            layout: KezinGalleryLayout.carousel,
          ),
        ),
        layout: _at(440),
      );
      final buttons = tester
          .widgetList<KezinIconButton>(find.byType(KezinIconButton))
          .toList();
      expect(buttons.first.semanticLabel, 'Previous image');
      expect(buttons.first.icon, KezinIcons.arrowForward);
      expect(buttons.last.icon, KezinIcons.arrowBack);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await _settle(tester);
      expect(counter('2 of 3'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settle(tester);
      expect(counter('1 of 3'), findsOneWidget);
    });

    testWidgets('the focused page shows the Primary ring', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await pumpAction(
        tester,
        KezinGallery(images: _photos(2), layout: KezinGalleryLayout.carousel),
        layout: _at(440),
      );
      ShapeDecoration? ring() {
        for (final box in tester.widgetList<DecoratedBox>(
          find.ancestor(
            of: find.byType(PageView),
            matching: find.byType(DecoratedBox),
          ),
        )) {
          final decoration = box.decoration;
          if (box.position == DecorationPosition.foreground &&
              decoration is ShapeDecoration) {
            return decoration;
          }
        }
        return null;
      }

      expect(ring(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final shape = ring()?.shape as RoundedRectangleBorder?;
      expect(
        shape?.side.color,
        tester.element(find.byType(PageView)).kezinColors.primary,
      );
      expect(shape?.borderRadius, KezinShape.radiusLarge);
    });

    testWidgets('fewer photos on the last one shows the new last one', (
      tester,
    ) async {
      final pages = <int>[];
      Widget gallery(int count) => KezinGallery(
        images: _photos(count),
        layout: KezinGalleryLayout.carousel,
        initialIndex: 2,
        onPageChanged: pages.add,
      );
      await pumpAction(tester, gallery(3), layout: _at(440));
      expect(counter('3 of 3'), findsOneWidget);
      await pumpAction(tester, gallery(2), layout: _at(440));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(counter('2 of 2'), findsOneWidget);
      final forward = tester
          .widgetList<KezinIconButton>(find.byType(KezinIconButton))
          .firstWhere((button) => button.icon == KezinIcons.arrowForward);
      expect(forward.onPressed, isNull);
    });

    testWidgets('the counter is announced as a live region', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        KezinGallery(images: _photos(2), layout: KezinGalleryLayout.carousel),
        layout: _at(440),
        locale: const Locale('ru'),
      );
      expect(
        tester.getSemantics(find.text('1 из 2')),
        matchesSemantics(label: '1 из 2', isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('a single photo shows no counter', (tester) async {
      await pumpAction(
        tester,
        KezinGallery(images: _photos(1), layout: KezinGalleryLayout.carousel),
        layout: _at(440),
      );
      expect(find.byType(KezinIconButton), findsNothing);
      expect(find.textContaining('of'), findsNothing);
    });

    testWidgets('a photo tap reports the current index', (tester) async {
      final taps = <int>[];
      await pumpAction(
        tester,
        KezinGallery(
          images: _photos(3),
          layout: KezinGalleryLayout.carousel,
          initialIndex: 1,
          onImageTap: taps.add,
        ),
        layout: _at(440),
      );
      expect(counter('2 of 3'), findsOneWidget);
      await tester.tap(find.byType(PageView));
      expect(taps, [1]);
    });
  });

  group('KezinGallery states', () {
    for (final layout in KezinGalleryLayout.values) {
      testWidgets('${layout.name} loading shows placeholders, announced', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpAction(
          tester,
          KezinGallery(
            images: const [],
            layout: layout,
            status: KezinGalleryStatus.loading,
          ),
          layout: _at(440),
        );
        expect(
          find.byType(KezinGalleryPlaceholder),
          findsNWidgets(layout == KezinGalleryLayout.grid ? 2 : 1),
        );
        expect(find.bySemanticsLabel('Loading'), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('empty and error show the caller widget only', (tester) async {
      const empty = Text('Пока нет фото');
      const error = Text('Ошибка');
      for (final (status, images, expected) in [
        (KezinGalleryStatus.empty, _photos(2), 'Пока нет фото'),
        (KezinGalleryStatus.loaded, <KezinGalleryImage>[], 'Пока нет фото'),
        (KezinGalleryStatus.error, _photos(2), 'Ошибка'),
      ]) {
        await pumpAction(
          tester,
          KezinGallery(
            images: images,
            status: status,
            emptyState: empty,
            errorState: error,
          ),
          layout: _at(440),
        );
        expect(find.text(expected), findsOneWidget);
        expect(find.byType(KezinGalleryTile), findsNothing);
        expect(find.byType(Text), findsOneWidget);
      }
    });

    testWidgets('no overflow at 320 and 1440 with text scale 2', (
      tester,
    ) async {
      for (final width in [320.0, 1440.0]) {
        for (final layout in KezinGalleryLayout.values) {
          await pumpAction(
            tester,
            KezinGallery(images: _photos(5), layout: layout),
            width: width,
            textScale: 2,
            layout: _at(width),
            locale: const Locale('kk'),
          );
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}
