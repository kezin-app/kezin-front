import 'package:admin_places/admin_places.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_picker.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_places/common/data/fakes/fake_place_catalog.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_form_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_media_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/features/place_form/data/datasources/fake_place_reference_remote_data_source.dart';
import 'package:admin_test_support/src/admin_places/features/places/data/datasources/fake_place_remote_data_source.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:shared/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

/// The staff roles the places screens are tested for.
const placesRoles = AdminStaffRole.values;

/// The roles that curate the catalog (BRQ-13 4.2: Admin full, Moderator
/// curates; `admin-autonomous-decisions.md` 205-x: Support is read-only, the
/// other three curate).
const placesCuratingRoles = {
  AdminStaffRole.superAdmin,
  AdminStaffRole.admin,
  AdminStaffRole.moderator,
};

/// The languages the matrices run in; ru is the pilot's language.
const placesLocales = [Locale('en'), Locale('ru'), Locale('kk')];

AdminPlacesLocalizations placesL10n(Locale locale) =>
    lookupAdminPlacesLocalizations(locale);

/// The operations of the fake servers a test holds, counts or fails.
abstract final class PlaceOps {
  static const list = FakePlaceRemoteDataSource.listOp;
  static const archive = FakePlaceRemoteDataSource.archiveOp;
  static const restore = FakePlaceRemoteDataSource.restoreOp;
  static const get = FakePlaceFormRemoteDataSource.getOp;
  static const create = FakePlaceFormRemoteDataSource.createOp;
  static const update = FakePlaceFormRemoteDataSource.updateOp;
  static const createUpload = FakePlaceMediaRemoteDataSource.createUploadOp;
  static const putFile = FakePlaceMediaRemoteDataSource.putFileOp;
  static const completeUpload = FakePlaceMediaRemoteDataSource.completeUploadOp;
  static const cities = FakePlaceReferenceRemoteDataSource.citiesOp;
  static const categories = FakePlaceReferenceRemoteDataSource.categoriesOp;
  static const search = FakePlaceReferenceRemoteDataSource.searchOp;
}

/// The seeded catalog the fake servers share, to change what they hold.
FakePlaceCatalog get seededPlaceCatalog => sl<FakePlaceCatalog>();

/// Names of the seeded places as the fake list returns them (Russian).
abstract final class SeededPlaces {
  /// Nature, active, confirmed 20 days ago.
  static const lake = 'Большое Алматинское озеро';

  /// Nature, active, confirmed 120 days ago: flagged.
  static const kokTobe = 'Парк Кок-Тобе';

  /// Nature, active, never confirmed: flagged.
  static const medeu = 'Тропа Медеу';

  /// Venue, active, confirmed 10 days ago.
  static const tary = 'Кафе «Тары»';

  /// Venue, active, confirmed 95 days ago: flagged.
  static const loft = 'Антикафе «Лофт»';

  /// Venue, archived, confirmed 200 days ago.
  static const arena = 'Спортзал «Арена»';

  static const lakeId = 'place-1';
  static const kokTobeId = 'place-2';
  static const medeuId = 'place-3';
  static const taryId = 'place-4';
  static const loftId = 'place-5';
  static const arenaId = 'place-6';
}

/// Starts the admin modules on the seeded fakes with [role] signed in.
Future<AdminFakeEnvironment> startPlacesEnvironment(
  AdminStaffRole role,
) async {
  final environment = await AdminFakeEnvironment.create(role: role);
  addTearDown(environment.dispose);
  return environment;
}

/// The shell hosts every screen in a `Scaffold`, which snackbars need;
/// `pumpAdminRoutes` does not add one, so the places section is mounted under
/// a host page that does. The screens and their routes are the real ones.
final placesTestRoutes = <AutoRoute>[
  AutoRoute(
    page: PageInfo(
      'AdminPlacesTestShellRoute',
      builder: (_) => const Scaffold(body: AutoRouter()),
    ),
    path: AdminSection.places.segment,
    children: adminPlacesRoutes.first.children,
  ),
];

/// Pumps the place list (`/home/places`) and lets the fake answer.
Future<AdminTestRouter> pumpPlaceList(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool settle = true,
}) async {
  final router = await pumpAdminRoutes(
    tester,
    routes: placesTestRoutes,
    path: AdminPlacesPaths.listPath,
    locale: locale,
  );
  if (settle) await settleAdmin(tester);
  return router;
}

/// Pumps the form of [placeId] (`new` adds a place) and lets the fake answer.
Future<AdminTestRouter> pumpPlaceForm(
  WidgetTester tester, {
  required String placeId,
  Locale locale = const Locale('en'),
  bool settle = true,
}) async {
  final router = await pumpAdminRoutes(
    tester,
    routes: placesTestRoutes,
    path: placeId == 'new'
        ? AdminPlacesPaths.newPlacePath
        : AdminPlacesPaths.placeOf(placeId),
    locale: locale,
  );
  if (settle) await settleAdmin(tester);
  return router;
}

/// A design-system button with [label].
Finder buttonLabeled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.label == label,
);

/// A design-system button whose semantic label is [semanticLabel].
Finder buttonSemantic(String semanticLabel) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.semanticLabel == semanticLabel,
);

/// The archive or restore dialog of the list.
Finder get stateChangeDialog => find.byType(KezinDialog<bool>);

/// A button with [label] inside the open dialog.
Finder dialogButton(String label) =>
    find.descendant(of: stateChangeDialog, matching: buttonLabeled(label));

/// Types [text] into the only text field of the open dialog.
Future<void> enterDialogReason(WidgetTester tester, String text) async {
  await tester.enterText(
    find.descendant(
      of: stateChangeDialog,
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pump();
}

/// Scrolls [finder] into view (the table scrolls sideways at 1280 px) and
/// taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

/// The browser's file dialog, which a test cannot open: a double that answers
/// with the file queued by [QueuedPhotoPicker.next] (a small JPEG when none is).
class QueuedPhotoPicker extends Mock implements PlacePhotoPicker {
  final List<PlacePhotoFile?> _queue = [];

  /// How many times the file dialog was opened.
  int opened = 0;

  /// The file of the next dialog; null closes it without a choice.
  void next(PlacePhotoFile? file) => _queue.add(file);

  /// A small JPEG named [filename].
  static PlacePhotoFile jpeg([String filename = 'lake.jpg']) => PlacePhotoFile(
    bytes: List.filled(2048, 1),
    filename: filename,
    contentType: 'image/jpeg',
  );

  @override
  FutureEither<PlacePhotoFile?> pick() async {
    opened++;
    return Right(_queue.isEmpty ? jpeg() : _queue.removeAt(0));
  }
}

/// Puts [QueuedPhotoPicker] in place of the browser's file dialog; call before the
/// form is pumped.
Future<QueuedPhotoPicker> useFakePhotoPicker() async {
  final picker = QueuedPhotoPicker();
  if (sl.isRegistered<PlacePhotoPicker>()) {
    await sl.unregister<PlacePhotoPicker>();
  }
  sl.registerSingleton<PlacePhotoPicker>(picker);
  return picker;
}

/// A design-system text field or area with [label].
Finder fieldLabeled(String label) => find.byWidgetPredicate(
  (widget) =>
      (widget is KezinTextField && widget.label == label) ||
      (widget is KezinTextArea && widget.label == label),
);

/// Types [text] into the field with [label], after scrolling it into view.
Future<void> enterField(
  WidgetTester tester,
  String label,
  String text,
) async {
  final input = find.descendant(
    of: fieldLabeled(label),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(input);
  await tester.enterText(input, text);
  await tester.pump();
}

/// The label of the field of one language of a text of the form.
String trioLabel(String label, String language) => '$label · $language';

/// Fills the names, the address and the map point of the form of a new place
/// (a nature place, which needs nothing else).
Future<void> fillNewNaturePlace(
  WidgetTester tester,
  AdminPlacesLocalizations l10n,
) async {
  final name = l10n.placeFormName;
  await enterField(tester, trioLabel(name, l10n.placeFormLanguageRu), 'Родник');
  await enterField(tester, trioLabel(name, l10n.placeFormLanguageKk), 'Бұлақ');
  await enterField(tester, trioLabel(name, l10n.placeFormLanguageEn), 'Spring');
  await chooseMapPoint(tester, l10n);
}

/// Picks "Kok-Tobe" in the map point dialog; the dialog sets the address.
Future<void> chooseMapPoint(
  WidgetTester tester,
  AdminPlacesLocalizations l10n,
) async {
  await tapVisible(tester, buttonLabeled(l10n.placeFormChooseOnMap));
  await settleAdmin(tester);
  await tester.enterText(
    find.descendant(
      of: find.byType(KezinDesktopLocationPicker),
      matching: find.byType(EditableText),
    ),
    'Kok',
  );
  await settleAdmin(tester);
  await tester.tap(find.byType(KezinLocationCard).first);
  await tester.pump();
  await tester.tap(buttonLabeled(l10n.placeFormPickerChoose));
  await settleAdmin(tester);
}
