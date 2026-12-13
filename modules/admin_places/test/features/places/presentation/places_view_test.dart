import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_places/admin_places.dart';
import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/domain/services/place_catalog_changes.dart';
import 'package:admin_places/src/features/places/domain/entities/place.dart';
import 'package:admin_places/src/features/places/domain/usecases/change_place_state_use_case.dart';
import 'package:admin_places/src/features/places/domain/usecases/list_places_use_case.dart';
import 'package:admin_places/src/features/places/domain/usecases/watch_place_changes_use_case.dart';
import 'package:admin_places/src/features/places/presentation/blocs/place_state_change/place_state_change_bloc.dart';
import 'package:admin_places/src/features/places/presentation/blocs/places/places_bloc.dart';
import 'package:admin_places/src/features/places/presentation/widgets/places_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/place_fixtures.dart';

class _MockList extends Mock implements ListPlacesUseCase {}

class _MockChange extends Mock implements ChangePlaceStateUseCase {}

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

/// A cell that shows a short text and is read as one starting with [text].
Finder _readAs(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is Text && (widget.semanticsLabel?.startsWith(text) ?? false),
);

void main() {
  late _MockList list;
  late _MockChange change;
  late List<String?> opened;

  setUpAll(() {
    registerFallbackValue(const PlaceListQuery());
    registerFallbackValue(
      const PlaceStateChange(
        placeId: 'x',
        target: PlaceState.archived,
        reason: 'x',
      ),
    );
  });

  setUp(() {
    list = _MockList();
    change = _MockChange();
    opened = [];
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        placePage([
          place(),
          place(
            id: 'place-2',
            name: 'Kok-Tobe Park',
            subtype: PlaceSubtype.park,
            checkedAt: '2026-07-01',
            flagged: true,
          ),
          place(
            id: 'place-3',
            name: 'Medeu Trail',
            subtype: PlaceSubtype.trail,
            checkedAt: null,
            flagged: true,
          ),
          place(
            id: 'place-6',
            name: 'Arena Sports Hall',
            kind: PlaceKind.venue,
            subtype: PlaceSubtype.sportsHall,
            state: PlaceState.archived,
            flagged: true,
          ),
        ]),
      ),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(2200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final places = PlacesBloc(
      list,
      WatchPlaceChangesUseCase(PlaceCatalogChanges()),
    )..add(const PlacesStartedEvent());
    addTearDown(places.close);
    final changes = PlaceStateChangeBloc(change);
    addTearDown(changes.close);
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
          body: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: places),
              BlocProvider.value(value: changes),
            ],
            child: PlacesView(onOpenForm: (id) async => opened.add(id)),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.widgetWithText(KezinButton, label),
  );

  Finder reasonField() => find.descendant(
    of: find.byType(KezinDialog<bool>),
    matching: find.byType(EditableText),
  );

  PlaceStateChange sent() =>
      verify(() => change(captureAny())).captured.single as PlaceStateChange;

  List<PlaceListQuery> queries() =>
      verify(() => list(captureAny())).captured.cast<PlaceListQuery>();

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows the confirmation date and the 90-day flag', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Places'), findsWidgets);
    expect(find.text('Big Almaty Lake'), findsOneWidget);
    // Two places were confirmed on the same day.
    expect(_readAs('Info confirmed on Nov 20, 2026'), findsNWidgets(2));
    expect(_readAs('Info confirmed on Jul 1, 2026'), findsOneWidget);
    expect(find.text('Info never confirmed'), findsOneWidget);
    // Three places are flagged by the server, one is not.
    expect(find.text('Not confirmed for 90 days'), findsNWidgets(3));
    expect(find.text('Nature'), findsWidgets);
    expect(find.text('Venue'), findsOneWidget);
    expect(find.text('Almalinsky'), findsWidgets);
    expect(find.text('Active'), findsWidgets);
    expect(find.text('Archived'), findsWidgets);
    expect(
      find.textContaining('An archived place disappears from the picker'),
      findsOneWidget,
    );
  });

  testWidgets('the Russian labels follow the interface language', (
    tester,
  ) async {
    await pump(tester, locale: const Locale('ru'));

    expect(_readAs('Данные подтверждены '), findsNWidgets(3));
    expect(find.text('Данные ещё не подтверждались'), findsOneWidget);
    expect(find.text('Не подтверждались 90 дней'), findsNWidgets(3));
  });

  testWidgets('the labels never use the banned wording', (tester) async {
    await pump(tester);
    for (final banned in ['checked', 'safe', 'verified']) {
      expect(find.textContaining(banned), findsNothing);
    }
  });

  testWidgets('sorting by the confirmation date asks the server for it', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Info confirmed'));
    await _settle(tester);
    var last = queries().last;
    expect(last.sortKey, PlaceSortKey.checkedAt);
    expect(last.ascending, isTrue);

    await tester.tap(find.text('Info confirmed'));
    await _settle(tester);
    last = queries().last;
    expect(last.sortKey, PlaceSortKey.checkedAt);
    expect(last.ascending, isFalse);
  });

  testWidgets('sorting by the last change and by name', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Last change'));
    await _settle(tester);
    expect(queries().last.sortKey, PlaceSortKey.updatedAt);

    await tester.tap(find.text('Name'));
    await _settle(tester);
    expect(queries().last.sortKey, PlaceSortKey.name);
  });

  testWidgets('the state filter and the flag filter reload from page 1', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(KezinSegmentedControl),
        matching: find.text('Archived'),
      ),
    );
    await _settle(tester);
    var last = queries().last;
    expect(last.state, PlaceState.archived);
    expect(last.page, 1);

    await tester.tap(find.text('Not confirmed for 90 days only'));
    await _settle(tester);
    last = queries().last;
    expect(last.notChecked90DaysOnly, isTrue);
    expect(last.state, PlaceState.archived);
  });

  testWidgets('archiving asks for a reason and sends it', (tester) async {
    when(() => change(any())).thenAnswer((_) async => const Right(unit));
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Archive').first);
    await _settle(tester);
    expect(find.text('Archive this place?'), findsOneWidget);
    expect(
      find.textContaining('keep their address and place card'),
      findsOneWidget,
    );
    await tester.enterText(reasonField(), 'Closed for repairs.');
    await tester.tap(dialogButton('Archive'));
    await _settle(tester);

    final request = sent();
    expect(request.placeId, 'place-1');
    expect(request.target, PlaceState.archived);
    expect(request.reason, 'Closed for repairs.');
    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(find.text('Place archived'), findsOneWidget);
    // The list is read again after the change.
    verify(() => list(any())).called(2);
  });

  testWidgets('restoring an archived place sends the active target', (
    tester,
  ) async {
    when(() => change(any())).thenAnswer((_) async => const Right(unit));
    await pump(tester);

    // Only the archived place offers Restore, and it offers no Archive.
    expect(find.widgetWithText(KezinButton, 'Restore'), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, 'Restore'));
    await _settle(tester);
    expect(find.text('Restore this place?'), findsOneWidget);
    await tester.enterText(reasonField(), 'Open again after repairs.');
    await tester.tap(dialogButton('Restore'));
    await _settle(tester);

    final request = sent();
    expect(request.placeId, 'place-6');
    expect(request.target, PlaceState.active);
    expect(find.text('Place restored'), findsOneWidget);
  });

  testWidgets('a reason that is too short is refused with no request', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Archive').first);
    await _settle(tester);
    await tester.enterText(reasonField(), 'no');
    await tester.tap(dialogButton('Archive'));
    await _settle(tester);

    verifyNever(() => change(any()));
    expect(find.text('Enter 5 to 1000 characters.'), findsOneWidget);
    expect(find.byType(KezinDialog<bool>), findsOneWidget);
  });

  testWidgets('cancel closes the dialog with no request', (tester) async {
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Archive').first);
    await _settle(tester);
    await tester.tap(dialogButton('Cancel'));
    await _settle(tester);

    verifyNever(() => change(any()));
    expect(find.byType(KezinDialog<bool>), findsNothing);
  });

  testWidgets('PLACE_ARCHIVED closes the dialog, reloads and says why', (
    tester,
  ) async {
    when(() => change(any())).thenAnswer(
      (_) async => Left(_failure(409, 'PLACE_ARCHIVED')),
    );
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Archive').first);
    await _settle(tester);
    await tester.enterText(reasonField(), 'Closed for repairs.');
    await tester.tap(dialogButton('Archive'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsNothing);
    expect(find.text('This place is already archived.'), findsOneWidget);
    verify(() => list(any())).called(2);
  });

  testWidgets('PLACE_NOT_ARCHIVED shows its message', (tester) async {
    when(() => change(any())).thenAnswer(
      (_) async => Left(_failure(409, 'PLACE_NOT_ARCHIVED')),
    );
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Restore'));
    await _settle(tester);
    await tester.enterText(reasonField(), 'Open again after repairs.');
    await tester.tap(dialogButton('Restore'));
    await _settle(tester);

    expect(find.text('This place is not in the archive.'), findsOneWidget);
  });

  testWidgets('another failure stays in the dialog', (tester) async {
    when(() => change(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Archive').first);
    await _settle(tester);
    await tester.enterText(reasonField(), 'Closed for repairs.');
    await tester.tap(dialogButton('Archive'));
    await _settle(tester);

    expect(find.byType(KezinDialog<bool>), findsOneWidget);
    expect(find.text('The change was not saved'), findsOneWidget);
  });

  testWidgets('Support reads the table and gets no archive or restore', (
    tester,
  ) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        placePage([
          place(),
          place(id: 'p2', state: PlaceState.archived),
        ], canManage: false),
      ),
    );
    await pump(tester);

    expect(find.text('Big Almaty Lake'), findsWidgets);
    expect(find.text('Archive'), findsNothing);
    expect(find.text('Restore'), findsNothing);
    expect(find.text('Add place'), findsNothing);
    // Support can still open a place to read it.
    expect(find.text('Open'), findsNWidgets(2));
    await tester.tap(find.widgetWithText(KezinButton, 'Open').first);
    await _settle(tester);
    expect(opened, ['place-1']);
  });

  testWidgets('Add place and Edit open the form, then the list reloads', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Add place'));
    await _settle(tester);
    expect(opened, [null]);
    await tester.tap(find.widgetWithText(KezinButton, 'Edit').first);
    await _settle(tester);
    expect(opened, [null, 'place-1']);
    // The list is read again each time the form is left.
    verify(() => list(any())).called(3);
  });

  testWidgets('a 403 shows "Not available for your role"', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.text('Big Almaty Lake'), findsNothing);
  });

  testWidgets('an empty list, a failed read with retry', (tester) async {
    when(() => list(any())).thenAnswer((_) async => Right(placePage([])));
    await pump(tester);
    expect(find.text('No places'), findsOneWidget);

    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await tester.tap(find.text('Refresh'));
    await _settle(tester);
    expect(find.text('Places did not load'), findsOneWidget);
  });

  testWidgets('a failed first read offers a retry', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(500, 'INTERNAL')),
    );
    await pump(tester);
    expect(find.text('Places did not load'), findsOneWidget);

    when(() => list(any())).thenAnswer(
      (_) async => Right(placePage([place()])),
    );
    await tester.tap(find.text('Retry'));
    await _settle(tester);
    expect(find.text('Big Almaty Lake'), findsOneWidget);
  });
}
