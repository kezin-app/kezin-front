import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/admin_places.dart';
import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/domain/services/place_catalog_changes.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_catalog.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_hours.dart';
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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/place_form_fixtures.dart';

class _MockRepository extends Mock implements PlaceFormRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

class _NoDrops implements PlacePhotoDropSource {
  @override
  StreamEither<PlacePhotoDropEvent> get events => const Stream.empty();
}

class _MockPicker extends Mock implements PlacePhotoPicker {}

class _MockPhotos extends Mock implements PlacePhotoRepository {}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AdminApiFailure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late int closed;
  late _MockPhotos photos;
  late _MockPicker picker;
  late PlacePhotoDropSource drops;

  setUpAll(() {
    registerFallbackValue(natureDraft());
    registerFallbackValue(placeRevision());
  });

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    closed = 0;
    photos = _MockPhotos();
    picker = _MockPicker();
    drops = _NoDrops();
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-1',
        email: 'm@example.test',
        displayName: 'M',
        role: AdminStaffRole.moderator,
      ),
    );
    when(
      () => repository.catalog(),
    ).thenAnswer((_) async => const Right(placeCatalog));
    when(
      () => repository.get(any()),
    ).thenAnswer((_) async => Right(placeDetails()));
    when(
      () => repository.create(any()),
    ).thenAnswer((_) async => Right(placeDetails()));
    when(
      () => repository.update(any(), any()),
    ).thenAnswer((_) async => Right(placeDetails()));
    when(() => repository.searchLocations(any())).thenAnswer(
      (_) async => const Right([
        PlaceLocation(
          name: 'Kok-Tobe',
          address: 'Kok-Tobe hill, Almaty',
          latitude: 43.2309,
          longitude: 76.9733,
        ),
      ]),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    String? placeId,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1600, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final form = PlaceFormBloc(LoadPlaceFormUseCase(repository, session))
      ..add(PlaceFormStartedEvent(placeId: placeId));
    final save = PlaceSaveBloc(
      SavePlaceUseCase(repository, session, PlaceCatalogChanges()),
    );
    final confirm = PlaceConfirmBloc(
      ConfirmPlaceInformationUseCase(
        repository,
        session,
        PlaceCatalogChanges(),
      ),
    );
    final search = PlaceLocationSearchBloc(
      SearchPlaceLocationsUseCase(repository),
    );
    final upload = PlacePhotoUploadBloc(
      UploadPlacePhotoUseCase(photos, picker, session),
    );
    addTearDown(upload.close);
    addTearDown(form.close);
    addTearDown(save.close);
    addTearDown(confirm.close);
    addTearDown(search.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: locale,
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
                BlocProvider.value(value: form),
                BlocProvider.value(value: save),
                BlocProvider.value(value: confirm),
                BlocProvider.value(value: search),
                BlocProvider.value(value: upload),
              ],
              child: PlaceFormBody(onClose: () => closed++),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  Finder fieldOf(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) =>
          (widget is KezinTextField && widget.label == label) ||
          (widget is KezinTextArea && widget.label == label),
    ),
    matching: find.byType(EditableText),
  );

  Future<void> type(WidgetTester tester, String label, String value) async {
    await tester.enterText(fieldOf(label), value);
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(KezinButton, label).first);
    await _settle(tester);
  }

  PlaceDraft sentCreate() =>
      verify(() => repository.create(captureAny())).captured.single
          as PlaceDraft;

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('a new place opens empty with the choices and the notices', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Add a place'), findsOneWidget);
    expect(find.text('Name · RU'), findsOneWidget);
    expect(find.text('Short description · RU'), findsOneWidget);
    expect(find.text('Access rules'), findsOneWidget);
    expect(find.text('Opening hours'), findsNothing);
    expect(find.text('Save'), findsOneWidget);
    // An existing place's confirmation action is not offered for a new one.
    expect(find.text('Information is still correct'), findsNothing);
    expect(
      find.textContaining('sets the confirmation date to today'),
      findsOneWidget,
    );
    expect(
      find.textContaining('notifies the Organizers of upcoming events'),
      findsOneWidget,
    );
    expect(find.text('No map point chosen yet.'), findsOneWidget);
    // Nothing about paid placement, promotion or ranking (BRQ-04 R13).
    for (final word in ['paid', 'Boost', 'promot', 'rank', 'sponsor']) {
      expect(find.textContaining(word), findsNothing);
    }
  });

  testWidgets('an empty form shows what is missing and sends nothing', (
    tester,
  ) async {
    await pump(tester);

    await tapButton(tester, 'Save');

    verifyNever(() => repository.create(any()));
    expect(
      find.text(
        'Some fields need your attention. They are marked in the form.',
      ),
      findsOneWidget,
    );
    expect(find.text('This field is required.'), findsWidgets);
    expect(find.text('No map point chosen yet.'), findsNothing);
    expect(closed, 0);
  });

  testWidgets('a nature place is saved with the typed texts and the point', (
    tester,
  ) async {
    await pump(tester);

    await type(tester, 'Name · RU', 'Кок-Тобе');
    await type(tester, 'Name · KK', 'Көктөбе');
    await type(tester, 'Name · EN', 'Kok-Tobe');
    await type(tester, 'How to get there · RU', 'Канатная дорога');
    await type(tester, 'Entry · RU', 'Вход свободный');

    await tapButton(tester, 'Choose on the map');
    await tester.enterText(
      find.descendant(
        of: find.byType(KezinDesktopLocationPicker),
        matching: find.byType(EditableText),
      ),
      'kok',
    );
    await _settle(tester);
    await tester.tap(find.text('Kok-Tobe').last);
    await _settle(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Choose this place'));
    await _settle(tester);

    expect(find.text('Map point: 43.23090, 76.97330'), findsOneWidget);
    expect(
      tester.widget<EditableText>(fieldOf('Address')).controller.text,
      'Kok-Tobe hill, Almaty',
    );
    await tapButton(tester, 'Save');

    final draft = sentCreate();
    expect(draft.kind, PlaceKind.nature);
    expect(draft.nameRu, 'Кок-Тобе');
    expect(draft.nameKk, 'Көктөбе');
    expect(draft.nameEn, 'Kok-Tobe');
    expect(draft.address, 'Kok-Tobe hill, Almaty');
    expect(draft.latitude, 43.2309);
    expect(draft.longitude, 76.9733);
    expect(draft.howToGet, const PlaceText(ru: 'Канатная дорога'));
    expect(draft.access?.entryText, const PlaceText(ru: 'Вход свободный'));
    expect(draft.hours, isNull);
    expect(draft.districtId, isNull);
    expect(draft.cityId, 'city-almaty');
    expect(find.text('Place saved'), findsOneWidget);
    expect(closed, 1);
  });

  testWidgets('Kazakh text without Russian is refused', (tester) async {
    await pump(tester);

    await type(tester, 'Tips · KK', 'Кеңес');
    await tapButton(tester, 'Save');

    verifyNever(() => repository.create(any()));
    expect(find.text('Write the Russian text first.'), findsOneWidget);
  });

  testWidgets('switching to a venue shows the weekly hours and exceptions', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Venue'));
    await _settle(tester);

    expect(find.text('Opening hours'), findsOneWidget);
    expect(find.text('Weekly hours'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('Sunday'), findsOneWidget);
    expect(find.text('Closed'), findsNWidgets(7));
    expect(find.text('Access rules'), findsNothing);
    // A subtype of a nature place no longer applies.
    await tapButton(tester, 'Save');
    expect(find.text('This value is not accepted.'), findsNothing);
    expect(find.text('This field is required.'), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Add an interval on Monday'));
    await _settle(tester);
    expect(find.text('Closed'), findsNWidgets(6));

    await tapButton(tester, 'Add exception');
    expect(find.text('Exception date'), findsOneWidget);
    expect(find.text('Closed that day'), findsOneWidget);
  });

  testWidgets('a venue keeps its hours when it is edited and saved', (
    tester,
  ) async {
    when(() => repository.get(any())).thenAnswer(
      (_) async => Right(
        placeDetails(
          draft: venueDraft(
            exceptions: const [PlaceHoursException(date: '2026-12-31')],
          ),
        ),
      ),
    );
    await pump(tester, placeId: 'place-1');

    expect(find.text('Edit place'), findsOneWidget);
    expect(find.text('Info confirmed on Nov 20, 2026'), findsOneWidget);
    await type(tester, 'Name · EN', 'Cafe Tary');
    await tapButton(tester, 'Save');

    final draft =
        verify(() => repository.update(placeRevision(), captureAny()))
                .captured
                .single
            as PlaceDraft;
    expect(draft.nameEn, 'Cafe Tary');
    expect(draft.hours, dailyHours);
    expect(draft.hoursExceptions.single.date, '2026-12-31');
    expect(draft.hoursExceptions.single.isClosed, isTrue);
    expect(draft.access, isNull);
    expect(draft.confirmChecked, isFalse);
  });

  testWidgets(
    '"Information is still correct" confirms without the typed text',
    (
      tester,
    ) async {
      when(() => repository.get(any())).thenAnswer(
        (_) async =>
            Right(placeDetails(checkedAt: '2026-08-01', flagged: true)),
      );
      when(() => repository.update(any(), any())).thenAnswer(
        (_) async => Right(placeDetails(checkedAt: '2026-12-01')),
      );
      await pump(tester, placeId: 'place-1');

      expect(find.text('Not confirmed for 90 days'), findsOneWidget);
      expect(find.text('Info confirmed on Aug 1, 2026'), findsOneWidget);
      await type(tester, 'Name · EN', 'Typed but not saved');
      await tapButton(tester, 'Information is still correct');

      final draft =
          verify(() => repository.update(placeRevision(), captureAny()))
                  .captured
                  .single
              as PlaceDraft;
      expect(draft.confirmChecked, isTrue);
      expect(draft.nameEn, 'Lake');
      expect(find.text('The confirmation date is now today'), findsOneWidget);
      expect(find.text('Info confirmed on Dec 1, 2026'), findsOneWidget);
      expect(find.text('Not confirmed for 90 days'), findsNothing);
      // The typed text is still in the form.
      expect(
        tester.widget<EditableText>(fieldOf('Name · EN')).controller.text,
        'Typed but not saved',
      );
    },
  );

  testWidgets('Support reads the place and cannot save or confirm', (
    tester,
  ) async {
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-2',
        email: 's@example.test',
        displayName: 'S',
        role: AdminStaffRole.support,
      ),
    );
    await pump(tester, placeId: 'place-1');

    expect(
      find.textContaining('can read the catalog but not change it'),
      findsOneWidget,
    );
    expect(find.text('Save'), findsNothing);
    expect(find.text('Information is still correct'), findsNothing);
    expect(find.text('Choose on the map'), findsNothing);
    expect(
      tester.widget<EditableText>(fieldOf('Name · RU')).controller.text,
      'Озеро',
    );
    expect(tester.widget<EditableText>(fieldOf('Name · RU')).readOnly, isTrue);
  });

  testWidgets('an archived place is read-only with a notice', (tester) async {
    when(() => repository.get(any())).thenAnswer(
      (_) async => Right(placeDetails(state: PlaceState.archived)),
    );
    await pump(tester, placeId: 'place-1');

    expect(find.textContaining('This place is archived'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('PLACE_ARCHIVED from the server stays on the form', (
    tester,
  ) async {
    when(() => repository.update(any(), any())).thenAnswer(
      (_) async => Left(_failure(409, 'PLACE_ARCHIVED')),
    );
    await pump(tester, placeId: 'place-1');

    await tapButton(tester, 'Save');

    expect(find.text('The place was not saved'), findsOneWidget);
    expect(
      find.text('This place is archived. Restore it to change it.'),
      findsOneWidget,
    );
    expect(closed, 0);
  });

  testWidgets(
    'PLACE_CHANGED says someone else changed it and keeps what was typed',
    (tester) async {
      when(() => repository.update(any(), any())).thenAnswer(
        (_) async => Left(_failure(409, 'PLACE_CHANGED')),
      );
      await pump(tester, placeId: 'place-1');

      await type(tester, 'Name · EN', 'My own change');
      await tapButton(tester, 'Save');

      expect(
        find.textContaining('Someone else changed this place'),
        findsOneWidget,
      );
      expect(
        tester.widget<EditableText>(fieldOf('Name · EN')).controller.text,
        'My own change',
      );
      expect(closed, 0);
      // The save carried the loaded version and nothing was read again.
      verify(() => repository.update(placeRevision(), any())).called(1);
      verify(() => repository.get('place-1')).called(1);
    },
  );

  testWidgets('a save after the confirmation starts from the new version', (
    tester,
  ) async {
    final confirmed = DateTime.utc(2026, 12, 1, 9, 0, 0, 654, 321);
    when(() => repository.update(any(), any())).thenAnswer(
      (_) async => Right(placeDetails(updatedAt: confirmed)),
    );
    await pump(tester, placeId: 'place-1');

    await tapButton(tester, 'Information is still correct');
    await tapButton(tester, 'Save');

    final sent = verify(
      () => repository.update(captureAny(), any()),
    ).captured;
    expect(sent, [
      placeRevision(),
      PlaceRevision(placeId: 'place-1', updatedAt: confirmed),
    ]);
  });

  for (final entry in {
    'PLACE_KIND_FIELDS_INVALID':
        'A venue needs opening hours and a nature place needs access rules.',
    'PLACE_HOURS_INVALID': 'The opening hours or the exceptions do not add up.',
    'CATALOG_ITEM_INVALID':
        'A city, district or category is not in the catalog.',
  }.entries) {
    testWidgets('${entry.key} shows its message', (tester) async {
      when(() => repository.update(any(), any())).thenAnswer(
        (_) async => Left(_failure(422, entry.key)),
      );
      await pump(tester, placeId: 'place-1');

      await tapButton(tester, 'Save');

      expect(find.text(entry.value), findsOneWidget);
    });
  }

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(() => repository.get(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester, placeId: 'place-1');

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });

  testWidgets('a missing place says so and goes back', (tester) async {
    when(() => repository.get(any())).thenAnswer(
      (_) async => Left(_failure(404, 'PLACE_NOT_FOUND')),
    );
    await pump(tester, placeId: 'nope');

    expect(find.text('This place no longer exists.'), findsOneWidget);
    await tester.tap(find.text('Back to places').last);
    await _settle(tester);
    expect(closed, 1);
  });

  testWidgets('a failed load offers a retry', (tester) async {
    when(() => repository.get(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester, placeId: 'place-1');
    expect(find.text('The place did not load'), findsOneWidget);

    when(() => repository.get(any())).thenAnswer(
      (_) async => Right(placeDetails()),
    );
    await tester.tap(find.text('Retry'));
    await _settle(tester);
    expect(find.text('Edit place'), findsOneWidget);
  });

  testWidgets('the form follows the interface language', (tester) async {
    await pump(tester, locale: const Locale('ru'));

    expect(find.text('Новое место'), findsOneWidget);
    expect(find.text('Сохранить'), findsOneWidget);
    expect(find.text('Правила доступа'), findsOneWidget);
  });
}
