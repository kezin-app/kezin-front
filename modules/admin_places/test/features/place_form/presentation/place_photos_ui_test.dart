import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/places_ui_harness.dart';

/// Photos of a place on the real fake servers (BRQ-13 S6 step 1; BRQ-04 S7;
/// D-24; decisions 205-3): who may add them, the upload states, the refusals
/// of a file, alt text in three languages before saving, order and removal.
/// Run in Russian.
const _locale = Locale('ru');

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinIconButton && widget.semanticLabel == label,
);

void main() {
  final l10n = placesL10n(_locale);

  Future<QueuedPhotoPicker> openNewPlace(
    WidgetTester tester, {
    AdminStaffRole role = AdminStaffRole.moderator,
  }) async {
    await startPlacesEnvironment(role);
    final picker = await useFakePhotoPicker();
    await pumpPlaceForm(tester, placeId: 'new', locale: _locale);
    return picker;
  }

  Future<void> addPhoto(WidgetTester tester) async {
    await tapVisible(tester, buttonLabeled(l10n.placeFormPhotoChoose));
    await settleAdmin(tester);
  }

  for (final role in placesRoles) {
    testWidgets('the photo upload is offered to ${role.name} as the role '
        'allows', (tester) async {
      await startPlacesEnvironment(role);
      await useFakePhotoPicker();
      await pumpPlaceForm(
        tester,
        placeId: SeededPlaces.lakeId,
        locale: _locale,
      );

      expect(
        buttonLabeled(l10n.placeFormPhotoChoose),
        placesCuratingRoles.contains(role) ? findsOneWidget : findsNothing,
      );
      expect(find.text(l10n.placeFormSectionPhotos), findsWidgets);
    });
  }

  testWidgets('an uploaded photo is the cover and needs alt text', (
    tester,
  ) async {
    await openNewPlace(tester);
    await addPhoto(tester);

    expect(find.text(l10n.placeFormPhotoCover), findsOneWidget);
    expect(
      fieldLabeled(trioLabel(l10n.placeFormPhotoAlt, l10n.placeFormLanguageKk)),
      findsOneWidget,
    );
    expect(_iconButton(l10n.placeFormPhotoRemove(1)), findsOneWidget);
    expect(FakeCallControl.instance.calls(PlaceOps.completeUpload), 1);
  });

  testWidgets('saving a photo without alt text in three languages is refused', (
    tester,
  ) async {
    await openNewPlace(tester);
    await fillNewNaturePlace(tester, l10n);
    await addPhoto(tester);
    await enterField(
      tester,
      trioLabel(l10n.placeFormPhotoAlt, l10n.placeFormLanguageRu),
      'Озеро',
    );

    await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
    await tester.pump();

    expect(find.text(l10n.placeFormPhotoAltMissing), findsOneWidget);
    expect(FakeCallControl.instance.calls(PlaceOps.create), 0);

    await enterField(
      tester,
      trioLabel(l10n.placeFormPhotoAlt, l10n.placeFormLanguageKk),
      'Көл',
    );
    await enterField(
      tester,
      trioLabel(l10n.placeFormPhotoAlt, l10n.placeFormLanguageEn),
      'Lake',
    );
    await tapVisible(tester, buttonLabeled(l10n.placeFormSave));
    await settleAdmin(tester);

    expect(FakeCallControl.instance.calls(PlaceOps.create), 1);
    expect(find.text(l10n.placeFormSaved), findsOneWidget);
  });

  testWidgets('a file that is not an image is refused before any request', (
    tester,
  ) async {
    final picker = await openNewPlace(tester);
    picker.next(
      PlacePhotoFile(
        bytes: List.filled(64, 1),
        filename: 'notes.gif',
        contentType: 'image/gif',
      ),
    );
    await addPhoto(tester);

    expect(find.text(l10n.placeFormPhotoErrorFormat), findsOneWidget);
    expect(FakeCallControl.instance.calls(PlaceOps.createUpload), 0);
    expect(find.text(l10n.placeFormPhotoCover), findsNothing);
  });

  testWidgets('a file over 10 MB is refused before any request', (
    tester,
  ) async {
    final picker = await openNewPlace(tester);
    picker.next(
      PlacePhotoFile(
        bytes: List.filled(PlacePhotoRules.maxBytes + 1, 1),
        filename: 'huge.jpg',
        contentType: 'image/jpeg',
      ),
    );
    await addPhoto(tester);

    expect(find.text(l10n.placeFormPhotoErrorTooLarge), findsOneWidget);
    expect(FakeCallControl.instance.calls(PlaceOps.createUpload), 0);
  });

  testWidgets('a failed upload says why and Try again sends the same file', (
    tester,
  ) async {
    final picker = await openNewPlace(tester);
    FakeCallControl.instance.failNext(PlaceOps.createUpload);
    await addPhoto(tester);

    expect(find.text(l10n.placesError), findsOneWidget);
    expect(find.text('lake.jpg'), findsOneWidget);
    expect(find.text(l10n.placeFormPhotoCover), findsNothing);

    await tapVisible(tester, buttonLabeled(l10n.placeFormPhotoRetry));
    await settleAdmin(tester);

    expect(picker.opened, 1, reason: 'the file dialog is not opened again');
    expect(FakeCallControl.instance.calls(PlaceOps.createUpload), 2);
    expect(find.text(l10n.placeFormPhotoCover), findsOneWidget);
  });

  testWidgets('Dismiss drops a failed upload', (tester) async {
    await openNewPlace(tester);
    FakeCallControl.instance.failNext(PlaceOps.completeUpload);
    await addPhoto(tester);
    expect(find.text('lake.jpg'), findsOneWidget);

    await tapVisible(tester, buttonLabeled(l10n.placeFormPhotoDismiss));
    await tester.pump();

    expect(find.text('lake.jpg'), findsNothing);
    expect(buttonLabeled(l10n.placeFormPhotoChoose), findsOneWidget);
  });

  testWidgets('closing the file dialog adds nothing and asks nothing', (
    tester,
  ) async {
    final picker = await openNewPlace(tester);
    picker.next(null);
    await addPhoto(tester);

    expect(find.text(l10n.placeFormPhotoCover), findsNothing);
    expect(FakeCallControl.instance.calls(PlaceOps.createUpload), 0);
  });

  testWidgets('photos are ordered with the move buttons and removed', (
    tester,
  ) async {
    await openNewPlace(tester);
    await addPhoto(tester);
    await addPhoto(tester);

    expect(find.text(l10n.placeFormPhotoCover), findsOneWidget);
    expect(find.text(l10n.placeFormPhotoPosition(2, 2)), findsWidgets);
    final up = _iconButton(l10n.placeFormPhotoMoveUp(1));
    final down = _iconButton(l10n.placeFormPhotoMoveDown(2));
    expect(tester.widget<KezinIconButton>(up).onPressed, isNull);
    expect(tester.widget<KezinIconButton>(down).onPressed, isNull);

    await tapVisible(tester, _iconButton(l10n.placeFormPhotoMoveUp(2)));
    await tester.pump();
    expect(find.text(l10n.placeFormPhotoCover), findsOneWidget);

    await tapVisible(tester, _iconButton(l10n.placeFormPhotoRemove(2)));
    await tester.pump();
    expect(_iconButton(l10n.placeFormPhotoRemove(2)), findsNothing);
    expect(_iconButton(l10n.placeFormPhotoRemove(1)), findsOneWidget);
  });

  // The upload bar of `KezinDesktopPhotoUpload` is drawn by the design system
  // as a separate progress line, and its choose button has no loading state,
  // so the project rule (progress on the button that started the action)
  // cannot be met inside the module.
  group(
    'the photo upload shows its progress on the button that started it',
    skip:
        'KezinDesktopPhotoUpload draws a separate progress bar and its choose '
        'button has no loading state: needs modules/design_system change',
    () {
      testWidgets('loads on the Choose a file button', (tester) async {
        await openNewPlace(tester);
        await expectActionLoadsOnItsButton(
          tester,
          button: buttonLabeled(l10n.placeFormPhotoChoose),
          operation: PlaceOps.createUpload,
        );
      });
    },
  );
}
