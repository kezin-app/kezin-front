// The photos of the event form (BRQ-04 R7, A17, AC15, FR-048; spec 105-3): the
// picker, the checks before any request, the reasons of a refusal, the
// order, the one shared description and its effect on publishing.

import 'package:client_events/src/features/event_editor/data/api/event_media/kezin_event_media_api.dart'
    show MediaObjectResponseRejectionReason;
import 'package:client_events/src/features/event_editor/domain/entities/draft_photo.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_photos_section.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'event_editor_test_support.dart';

List<DraftPhoto> _photos(int count) => [
  for (var i = 0; i < count; i++)
    DraftPhoto(
      mediaId: 'media-seed-$i',
      url: 'https://media.invalid/seed-$i.jpg',
    ),
];

AppPickedFile _gif(String name) => AppPickedFile(
  bytes: List.filled(1024, 1),
  filename: name,
  sourcePath: '/tmp/$name',
  contentType: 'image/gif',
);

AppPickedFile _noType(String name) => AppPickedFile(
  bytes: List.filled(1024, 1),
  filename: name,
  sourcePath: '/tmp/$name',
);

FakeEventPhotoPicker get _picker => sl<FakeEventPhotoPicker>();

Finder get _thumbnails => find.byType(EventEditorPhotoThumbnail);

Finder get _addTile => find.byType(EventEditorPhotoAddTile);

Future<void> _openForm(
  WidgetTester tester, {
  List<DraftPhoto> photos = const [],
  String alt = '',
  DraftVisibility visibility = DraftVisibility.private,
  Size size = clientPhoneSize,
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  await pumpEditor(
    tester,
    viewer: member,
    draft: readyDraft(
      visibility: visibility,
      photos: photos,
      photosAltText: alt,
    ),
    size: size,
    locale: locale,
    textScale: textScale,
  );
  final l10n = await l10nFor(locale);
  await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
}

void main() {
  group('adding photos (BRQ-04 R7)', () {
    testWidgets('the picker is asked for the places still free and the '
        'accepted photos join the draft, the first as the cover', (
      tester,
    ) async {
      await _openForm(tester, photos: _photos(3));
      _picker.next = [
        FakeEventPhotoPicker.jpeg('a.jpg'),
        FakeEventPhotoPicker.jpeg('b.jpg'),
        FakeEventPhotoPicker.jpeg('c.jpg'),
      ];
      await tapAndSettle(tester, _addTile);
      expect(_picker.lastLimit, 2);
      expect(_thumbnails, findsNWidgets(5));
      expect((await keptDraft())?.photos, hasLength(5));
      expect(sl<FakeEventPhotoRemoteDataSource>().accepted, 2);
    });

    testWidgets('the first photo is the cover and nobody else is', (
      tester,
    ) async {
      await _openForm(tester, photos: _photos(2));
      final l10n = await l10nFor(const Locale('en'));
      expect(find.text(l10n.eventEditorPhotoCover), findsOneWidget);
    });

    testWidgets('with 5 photos the add tile is gone', (tester) async {
      await _openForm(tester, photos: _photos(5));
      expect(_thumbnails, findsNWidgets(5));
      expect(_addTile, findsNothing);
    });

    testWidgets('closing the picker without a choice changes nothing', (
      tester,
    ) async {
      await _openForm(tester, photos: _photos(1));
      _picker.next = const [];
      await tapAndSettle(tester, _addTile);
      expect(_thumbnails, findsNWidgets(1));
      expect(
        FakeCallControl.instance.calls(
          FakeEventPhotoRemoteDataSource.createUploadOp,
        ),
        0,
      );
    });

    testWidgets('a photo in flight shows its tile with the file name until '
        'the server has accepted it', (tester) async {
      await _openForm(tester);
      final l10n = await l10nFor(const Locale('en'));
      _picker.next = [FakeEventPhotoPicker.jpeg('walk.jpg')];
      FakeCallControl.instance.hold(
        FakeEventPhotoRemoteDataSource.completeUploadOp,
      );
      await tapAndSettle(tester, _addTile);
      expect(find.byType(EventEditorPhotoUploadTile), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.eventEditorPhotoUploading('walk.jpg')),
        findsOneWidget,
      );
      expect(_thumbnails, findsNothing);
      FakeCallControl.instance.release(
        FakeEventPhotoRemoteDataSource.completeUploadOp,
      );
      await settleClient(tester);
      expect(find.byType(EventEditorPhotoUploadTile), findsNothing);
      expect(_thumbnails, findsOneWidget);
    });

    // BRQ-04 R7 gives the upload no button, and CLAUDE.md says the progress
    // of an upload shows as the loading state of the button that started it,
    // "no separate progress bar or spinner". Here the add tile (a pressable,
    // not a design-system button) stays idle and a separate tile with a
    // spinner shows in the row. Founder decision needed: placeholder tile
    // (as above) or loading state of an "Add photos" button.
    testWidgets(
      'the upload loads on the button that started it (needs a founder '
      'decision: tile placeholder vs button loading state)',
      (tester) async {},
      skip: true,
    );
  });

  group('refused files (BRQ-04 R7, A17)', () {
    testWidgets('another format is refused with its reason before any '
        'request, and can be dismissed', (tester) async {
      await _openForm(tester);
      final l10n = await l10nFor(const Locale('en'));
      _picker.next = [_gif('party.gif')];
      await tapAndSettle(tester, _addTile);
      expect(
        find.text(l10n.eventEditorPhotoUnsupported('party.gif')),
        findsOneWidget,
      );
      expect(
        FakeCallControl.instance.calls(
          FakeEventPhotoRemoteDataSource.createUploadOp,
        ),
        0,
      );
      expect(_thumbnails, findsNothing);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotoDismiss));
      expect(
        find.text(l10n.eventEditorPhotoUnsupported('party.gif')),
        findsNothing,
      );
    });

    testWidgets('a file with no known type is refused the same way', (
      tester,
    ) async {
      await _openForm(tester);
      final l10n = await l10nFor(const Locale('en'));
      _picker.next = [_noType('scan.tiff')];
      await tapAndSettle(tester, _addTile);
      expect(
        find.text(l10n.eventEditorPhotoUnsupported('scan.tiff')),
        findsOneWidget,
      );
    });

    testWidgets('a file over 10 MB is refused with its reason before any '
        'request', (tester) async {
      await _openForm(tester);
      final l10n = await l10nFor(const Locale('en'));
      _picker.next = [
        FakeEventPhotoPicker.jpeg('big.jpg', kilobytes: 11 * 1024),
      ];
      await tapAndSettle(tester, _addTile);
      expect(
        find.text(l10n.eventEditorPhotoTooLarge('big.jpg')),
        findsOneWidget,
      );
      expect(
        FakeCallControl.instance.calls(
          FakeEventPhotoRemoteDataSource.createUploadOp,
        ),
        0,
      );
    });

    testWidgets('a file the content check rejects stays in the list with its '
        'reason and is not part of the draft', (tester) async {
      await _openForm(tester);
      final l10n = await l10nFor(const Locale('en'));
      sl<FakeEventPhotoRemoteDataSource>().rejectNext =
          MediaObjectResponseRejectionReason.unreadable;
      _picker.next = [FakeEventPhotoPicker.jpeg('broken.jpg')];
      await tapAndSettle(tester, _addTile);
      expect(
        find.text(l10n.eventEditorPhotoUnreadable('broken.jpg')),
        findsOneWidget,
      );
      expect(_thumbnails, findsNothing);
      expect((await keptDraft())?.photos, isEmpty);
    });

    testWidgets('an upload that fails says so and can be tried again', (
      tester,
    ) async {
      await _openForm(tester);
      final l10n = await l10nFor(const Locale('en'));
      FakeCallControl.instance.failNextOffline(
        FakeEventPhotoRemoteDataSource.putBytesOp,
      );
      _picker.next = [FakeEventPhotoPicker.jpeg('walk.jpg')];
      await tapAndSettle(tester, _addTile);
      expect(
        find.text(l10n.eventEditorPhotoFailed('walk.jpg')),
        findsOneWidget,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPhotoDismiss));
      await tapAndSettle(tester, _addTile);
      expect(_thumbnails, findsOneWidget);
    });
  });

  group('order and removal', () {
    testWidgets('moving the selected photo changes the cover', (tester) async {
      await _openForm(tester, photos: _photos(3));
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, _thumbnails.at(1));
      await tapAndSettle(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is KezinIconButton &&
              w.semanticLabel == l10n.eventEditorPhotoMoveLeft,
        ),
      );
      expect(
        (await keptDraft())?.photos.map((p) => p.mediaId).toList(),
        ['media-seed-1', 'media-seed-0', 'media-seed-2'],
      );
    });

    testWidgets('the first photo cannot move left, the last cannot move '
        'right', (tester) async {
      await _openForm(tester, photos: _photos(2));
      final l10n = await l10nFor(const Locale('en'));
      KezinIconButton button(String label) => tester.widget(
        find.byWidgetPredicate(
          (w) => w is KezinIconButton && w.semanticLabel == label,
        ),
      );
      expect(button(l10n.eventEditorPhotoMoveLeft).onPressed, isNull);
      expect(button(l10n.eventEditorPhotoMoveRight).onPressed, isNotNull);
      await tapAndSettle(tester, _thumbnails.at(1));
      expect(button(l10n.eventEditorPhotoMoveRight).onPressed, isNull);
    });

    testWidgets('removing a photo drops it from the draft', (tester) async {
      await _openForm(tester, photos: _photos(2));
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is KezinIconButton &&
              w.semanticLabel == l10n.eventEditorPhotoRemove,
        ),
      );
      expect(_thumbnails, findsOneWidget);
      expect((await keptDraft())?.photos, hasLength(1));
    });
  });

  group('the shared description (BRQ-04 R7, A17, AC15)', () {
    testWidgets('the description field shows only with photos', (tester) async {
      await _openForm(tester);
      final l10n = await l10nFor(const Locale('en'));
      expect(fieldLabelled(l10n.eventEditorPhotosAltLabel), findsNothing);
      _picker.next = [FakeEventPhotoPicker.jpeg('a.jpg')];
      await tapAndSettle(tester, _addTile);
      expect(fieldLabelled(l10n.eventEditorPhotosAltLabel), findsOneWidget);
    });

    testWidgets('one description over 120 characters shows its error at once '
        'and blocks Publish (R7)', (tester) async {
      await _openForm(tester, photos: _photos(2));
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(tester, l10n.eventEditorPhotosAltLabel, 'x' * 121);
      expect(find.text(l10n.eventEditorErrorLength(1, 120)), findsOneWidget);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(serverEvents.created, isEmpty);
    });

    testWidgets('photos with no description publish (AC15)', (tester) async {
      await _openForm(tester, photos: _photos(2));
      final l10n = await l10nFor(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      expect(serverEvents.created, hasLength(1));
      final request = sl<FakeEventPublishRemoteDataSource>().requests.single;
      expect(request.photos, hasLength(2));
    });

    testWidgets('a description applies to every photo of the event (AC15)', (
      tester,
    ) async {
      await _openForm(tester, photos: _photos(3));
      final l10n = await l10nFor(const Locale('en'));
      await typeInto(
        tester,
        l10n.eventEditorPhotosAltLabel,
        'Hikers on a ridge',
      );
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorPublish));
      final photos =
          sl<FakeEventPublishRemoteDataSource>().requests.single.photos;
      expect(photos, hasLength(3));
      expect(
        photos?.every((photo) => photo.altText == 'Hikers on a ridge'),
        isTrue,
      );
    });

    testWidgets('a photo with no description is still named for a screen '
        'reader (NFR-06)', (tester) async {
      await _openForm(tester, photos: _photos(2));
      final l10n = await l10nFor(const Locale('en'));
      expect(
        find.bySemanticsLabel(l10n.eventEditorPhotoPosition(1, 2)),
        findsOneWidget,
      );
    });
  });

  group('layout', () {
    testClientLayouts('five photos, a refusal and a long description', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: member);
      addTearDown(env.dispose);
      await keepDraft(
        readyDraft(
          photos: _photos(5),
          photosAltText: 'Өте ұзын сипаттама: таудағы серуен ' * 3,
        ),
      );
      await layout.pump(
        tester,
        routes: editorTestRoutes,
        path: '/create-event',
      );
      final l10n = await l10nFor(layout.locale);
      await tapAndSettle(tester, buttonLabelled(l10n.eventEditorContinueDraft));
      expect(_thumbnails, findsNWidgets(5));
    });
  });
}
