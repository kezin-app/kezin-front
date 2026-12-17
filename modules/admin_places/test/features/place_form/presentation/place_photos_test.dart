import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/admin_places.dart';
import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/domain/services/place_catalog_changes.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_text.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_form_repository.dart';
import 'package:admin_places/src/features/place_form/domain/repositories/place_photo_repository.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_drop_source.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_picker.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/confirm_place_information_use_case.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/load_place_form_use_case.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/save_place_use_case.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/search_place_locations_use_case.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/upload_place_photo_use_case.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_confirm/place_confirm_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_form/place_form_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_location_search/place_location_search_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_photo_upload/place_photo_upload_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_save/place_save_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/screens/admin_place_form_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

import '../../../helpers/place_form_fixtures.dart';

class _MockForm extends Mock implements PlaceFormRepository {}

class _MockPhotos extends Mock implements PlacePhotoRepository {}

class _MockPicker extends Mock implements PlacePhotoPicker {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

class _Drops implements PlacePhotoDropSource {
  final controller = StreamController<PlacePhotoDropEvent>.broadcast();

  @override
  StreamEither<PlacePhotoDropEvent> get events =>
      controller.stream.map(Right.new);
}

const _ticket = PlaceUploadTicket(
  mediaId: 'media-9',
  uploadUrl: 'https://storage.example.test/media-9',
  headers: {},
);

PlacePhotoFile _file({
  String name = 'lake.jpg',
  int size = 2048,
  String type = 'image/jpeg',
}) => PlacePhotoFile(
  bytes: List.filled(size, 1),
  filename: name,
  contentType: type,
);

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _MockForm form;
  late _MockPhotos photos;
  late _MockPicker picker;
  late _MockSession session;
  late _Drops drops;

  setUpAll(() {
    registerFallbackValue(natureDraft());
    registerFallbackValue(placeRevision());
    registerFallbackValue(_ticket);
    registerFallbackValue(<int>[]);
  });

  setUp(() {
    form = _MockForm();
    photos = _MockPhotos();
    picker = _MockPicker();
    session = _MockSession();
    drops = _Drops();
    addTearDown(drops.controller.close);
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-1',
        email: 'm@example.test',
        displayName: 'M',
        role: AdminStaffRole.moderator,
      ),
    );
    when(() => form.catalog())
        .thenAnswer((_) async => const Right(placeCatalog));
    when(() => form.get(any())).thenAnswer(
      (_) async =>
          Right(placeDetails(draft: natureDraft(photos: threePhotos()))),
    );
    when(() => form.create(any()))
        .thenAnswer((_) async => Right(placeDetails()));
    when(
      () => form.update(any(), any()),
    ).thenAnswer((_) async => Right(placeDetails()));
    when(
      () => photos.reserve(
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
      ),
    ).thenAnswer((_) async => const Right(_ticket));
    when(
      () => photos.put(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => photos.complete(any())).thenAnswer(
      (_) async => const Right(
        PlacePhoto(
          mediaId: 'media-9',
          imageUrl: 'https://media.example.test/9.jpg',
        ),
      ),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    String? placeId = 'place-1',
    AdminStaffRole role = AdminStaffRole.moderator,
  }) async {
    when(() => session.currentStaff).thenReturn(
      AdminCurrentStaff(
        userId: 'staff-1',
        email: 'm@example.test',
        displayName: 'M',
        role: role,
      ),
    );
    tester.view.physicalSize = const Size(1600, 7000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final formBloc = PlaceFormBloc(LoadPlaceFormUseCase(form, session))
      ..add(PlaceFormStartedEvent(placeId: placeId));
    final save = PlaceSaveBloc(
      SavePlaceUseCase(form, session, PlaceCatalogChanges()),
    );
    final confirm = PlaceConfirmBloc(
      ConfirmPlaceInformationUseCase(form, session, PlaceCatalogChanges()),
    );
    final search = PlaceLocationSearchBloc(SearchPlaceLocationsUseCase(form));
    final upload = PlacePhotoUploadBloc(
      UploadPlacePhotoUseCase(photos, picker, session),
    );
    for (final bloc in [formBloc, save, confirm, search, upload]) {
      addTearDown(bloc.close);
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminPlacesLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: AdminPlacesLocalizations.supportedLocales,
        home: Scaffold(
          body: RepositoryProvider<PlacePhotoDropSource>.value(
            value: drops,
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: formBloc),
                BlocProvider.value(value: save),
                BlocProvider.value(value: confirm),
                BlocProvider.value(value: search),
                BlocProvider.value(value: upload),
              ],
              child: PlaceFormBody(onClose: () {}),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  Finder altRu(int position) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is KezinTextField && widget.label == 'Alt text · RU',
    ),
    matching: find.byType(EditableText),
  );

  List<String> altRuTexts(WidgetTester tester) => [
    for (final element in altRu(0).evaluate())
      tester
          .widget<EditableText>(find.byWidget(element.widget))
          .controller
          .text,
  ];

  PlaceDraft sentUpdate() =>
      verify(() => form.update(placeRevision(), captureAny())).captured.single
          as PlaceDraft;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder.first);
    await _settle(tester);
  }

  testWidgets('the photos show in order, the first as the cover', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Photos'), findsWidgets);
    expect(find.text('Cover'), findsOneWidget);
    expect(find.text('Photo 2 of 3'), findsOneWidget);
    expect(find.text('Photo 3 of 3'), findsOneWidget);
    expect(altRuTexts(tester), ['Фото 1', 'Фото 2', 'Фото 3']);
    expect(find.text('Add a photo'), findsOneWidget);
    expect(find.text('JPEG, PNG or HEIC, up to 10 MB'), findsOneWidget);
    expect(find.text('Choose a file'), findsOneWidget);
  });

  testWidgets('the move buttons change the order and the cover', (
    tester,
  ) async {
    await pump(tester);

    // The first photo cannot move up and the last cannot move down.
    expect(
      tester
          .widget<KezinIconButton>(
            find.byWidgetPredicate(
              (w) =>
                  w is KezinIconButton && w.semanticLabel == 'Move photo 1 up',
            ),
          )
          .onPressed,
      isNull,
    );
    await tap(tester, find.bySemanticsLabel('Move photo 3 up'));
    expect(altRuTexts(tester), ['Фото 1', 'Фото 3', 'Фото 2']);
    await tap(tester, find.bySemanticsLabel('Move photo 2 up'));
    expect(altRuTexts(tester), ['Фото 3', 'Фото 1', 'Фото 2']);

    await tap(tester, find.widgetWithText(KezinButton, 'Save'));
    expect(sentUpdate().photos.map((photo) => photo.mediaId), [
      'media-3',
      'media-1',
      'media-2',
    ]);
  });

  testWidgets('a photo can be removed and the next becomes the cover', (
    tester,
  ) async {
    await pump(tester);

    await tap(tester, find.bySemanticsLabel('Remove photo 1'));

    expect(altRuTexts(tester), ['Фото 2', 'Фото 3']);
    expect(find.text('Cover'), findsOneWidget);
    expect(find.text('Photo 2 of 2'), findsOneWidget);
  });

  testWidgets('the handle reorders photos by pointer', (tester) async {
    await pump(tester);

    final handle = find.byWidgetPredicate(
      (w) => w is ReorderableDragStartListener && w.index == 0,
    );
    expect(handle, findsOneWidget);
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 400));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 100));
    await gesture.up();
    await _settle(tester);

    expect(altRuTexts(tester).first, isNot('Фото 1'));
  });

  testWidgets('choosing a file uploads it and adds a photo without alt text', (
    tester,
  ) async {
    when(() => picker.pick()).thenAnswer((_) async => Right(_file()));
    await pump(tester, placeId: null);
    expect(find.text('Photo 1 of 1'), findsNothing);

    await tap(tester, find.widgetWithText(KezinButton, 'Choose a file'));

    verifyInOrder([
      () => photos.reserve(contentType: 'image/jpeg', sizeBytes: 2048),
      () => photos.put(_ticket, any()),
      () => photos.complete('media-9'),
    ]);
    expect(find.text('Cover'), findsOneWidget);
    expect(altRuTexts(tester), ['']);
    // The area is empty again for the next photo.
    expect(find.text('Choose a file'), findsOneWidget);
  });

  testWidgets('a photo without alt text blocks the save and says so', (
    tester,
  ) async {
    when(() => picker.pick()).thenAnswer((_) async => Right(_file()));
    await pump(tester, placeId: null);
    await tap(tester, find.widgetWithText(KezinButton, 'Choose a file'));

    await tap(tester, find.widgetWithText(KezinButton, 'Save'));

    verifyNever(() => form.create(any()));
    expect(
      find.text('Write the alt text in Russian, Kazakh and English.'),
      findsOneWidget,
    );
  });

  testWidgets('with alt text in the three languages the photo is saved', (
    tester,
  ) async {
    when(() => picker.pick()).thenAnswer((_) async => Right(_file()));
    when(() => form.update(any(), any())).thenAnswer(
      (_) async => Right(placeDetails()),
    );
    await pump(tester);
    await tap(tester, find.widgetWithText(KezinButton, 'Choose a file'));
    expect(find.text('Photo 4 of 4'), findsOneWidget);
    for (final entry in {
      'Alt text · RU': 'Берег озера',
      'Alt text · KK': 'Көл жағасы',
      'Alt text · EN': 'The lake shore',
    }.entries) {
      await tester.enterText(
        find
            .descendant(
              of: find.byWidgetPredicate(
                (w) => w is KezinTextField && w.label == entry.key,
              ),
              matching: find.byType(EditableText),
            )
            .last,
        entry.value,
      );
    }

    await tap(tester, find.widgetWithText(KezinButton, 'Save'));

    final photo = sentUpdate().photos.last;
    expect(photo.mediaId, 'media-9');
    expect(photo.altText.ru, 'Берег озера');
    expect(photo.altText.kk, 'Көл жағасы');
    expect(photo.altText.en, 'The lake shore');
  });

  for (final entry in {
    'MEDIA_TOO_LARGE': 'The file is larger than 10 MB.',
    'MEDIA_UNSUPPORTED_FORMAT': 'Use a JPEG, PNG or HEIC file.',
    'MEDIA_UNREADABLE': 'The file could not be read as an image.',
    'DEPENDENCY_UNAVAILABLE':
        'The photo storage is unavailable. Try again in a moment.',
  }.entries) {
    testWidgets('${entry.key} shows its message and Try again retries', (
      tester,
    ) async {
      when(() => picker.pick()).thenAnswer((_) async => Right(_file()));
      when(() => photos.complete(any())).thenAnswer(
        (_) async => Left(_failure(422, entry.key)),
      );
      await pump(tester);

      await tap(tester, find.widgetWithText(KezinButton, 'Choose a file'));

      expect(find.text(entry.value), findsOneWidget);
      expect(find.text('Photo 4 of 4'), findsNothing);

      when(() => photos.complete(any())).thenAnswer(
        (_) async => const Right(
          PlacePhoto(mediaId: 'media-9', imageUrl: 'https://m.test/9.jpg'),
        ),
      );
      await tap(tester, find.widgetWithText(KezinButton, 'Try again'));
      expect(find.text(entry.value), findsNothing);
      expect(find.text('Photo 4 of 4'), findsOneWidget);
      // The same file was sent again, not a new dialog.
      verify(() => picker.pick()).called(1);
    });
  }

  testWidgets('Dismiss clears a failed upload', (tester) async {
    when(() => picker.pick()).thenAnswer(
      (_) async => Right(_file(name: 'doc.gif', type: 'image/gif')),
    );
    await pump(tester);

    await tap(tester, find.widgetWithText(KezinButton, 'Choose a file'));
    expect(find.text('Use a JPEG, PNG or HEIC file.'), findsOneWidget);
    verifyNever(
      () => photos.reserve(
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
      ),
    );

    await tap(tester, find.widgetWithText(KezinButton, 'Dismiss'));
    expect(find.text('Use a JPEG, PNG or HEIC file.'), findsNothing);
    expect(find.text('Choose a file'), findsOneWidget);
  });

  testWidgets('a file dragged over the area lights it and a drop uploads it', (
    tester,
  ) async {
    await pump(tester);
    KezinDesktopPhotoUpload area() => tester.widget<KezinDesktopPhotoUpload>(
      find.byType(KezinDesktopPhotoUpload),
    );
    expect(area().dragOver, isFalse);

    drops.controller.add(const PlacePhotoDragEnteredEvent());
    await _settle(tester);
    expect(area().dragOver, isTrue);

    drops.controller.add(const PlacePhotoDragLeftEvent());
    await _settle(tester);
    expect(area().dragOver, isFalse);

    drops.controller.add(const PlacePhotoDragEnteredEvent());
    drops.controller.add(
      PlacePhotoDroppedEvent(_file(name: 'dropped.png', type: 'image/png')),
    );
    await _settle(tester);

    verify(
      () => photos.reserve(contentType: 'image/png', sizeBytes: 2048),
    ).called(1);
    verifyNever(() => picker.pick());
    expect(find.text('Photo 4 of 4'), findsOneWidget);
    expect(area().dragOver, isFalse);
  });

  testWidgets('at 10 photos the upload area gives way to a note', (
    tester,
  ) async {
    when(() => form.get(any())).thenAnswer(
      (_) async => Right(
        placeDetails(
          draft: natureDraft(
            photos: [
              for (var i = 1; i <= 10; i++)
                PlacePhoto(
                  mediaId: 'media-$i',
                  altText: PlaceText(ru: 'a$i', kk: 'b$i', en: 'c$i'),
                ),
            ],
          ),
        ),
      ),
    );
    await pump(tester);

    expect(find.byType(KezinDesktopPhotoUpload), findsNothing);
    expect(
      find.text('The place has 10 photos. Remove one to add another.'),
      findsOneWidget,
    );

    await tap(tester, find.bySemanticsLabel('Remove photo 10'));
    expect(find.byType(KezinDesktopPhotoUpload), findsOneWidget);
  });

  testWidgets('Support sees the photos with no way to change them', (
    tester,
  ) async {
    await pump(tester, role: AdminStaffRole.support);

    expect(altRuTexts(tester), ['Фото 1', 'Фото 2', 'Фото 3']);
    expect(find.byType(KezinDesktopPhotoUpload), findsNothing);
    expect(find.bySemanticsLabel('Remove photo 1'), findsNothing);
    expect(find.bySemanticsLabel('Move photo 2 up'), findsNothing);
    expect(find.byType(ReorderableDragStartListener), findsNothing);
  });

  testWidgets('an archived place has no photo controls either', (tester) async {
    when(() => form.get(any())).thenAnswer(
      (_) async => Right(
        placeDetails(
          state: PlaceState.archived,
          draft: natureDraft(photos: threePhotos()),
        ),
      ),
    );
    await pump(tester);

    expect(find.byType(KezinDesktopPhotoUpload), findsNothing);
    expect(find.bySemanticsLabel('Remove photo 1'), findsNothing);
  });

  testWidgets(
    'PLACE_PHOTO_ALT_TEXT_REQUIRED from the server shows its message',
    (
      tester,
    ) async {
      when(() => form.update(any(), any())).thenAnswer(
        (_) async => Left(_failure(422, 'PLACE_PHOTO_ALT_TEXT_REQUIRED')),
      );
      await pump(tester);

      await tap(tester, find.widgetWithText(KezinButton, 'Save'));

      expect(
        find.text('Every photo needs alt text in Russian, Kazakh and English.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('PLACE_PHOTO_INVALID from the server shows its message', (
    tester,
  ) async {
    when(() => form.update(any(), any())).thenAnswer(
      (_) async => Left(_failure(422, 'PLACE_PHOTO_INVALID')),
    );
    await pump(tester);

    await tap(tester, find.widgetWithText(KezinButton, 'Save'));

    expect(find.text('A photo of this place is not accepted.'), findsOneWidget);
  });
}
