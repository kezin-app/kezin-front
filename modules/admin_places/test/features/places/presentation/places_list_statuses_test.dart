import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/places_ui_harness.dart';

/// What the status of a place decides on its row (BRQ-13 S6 steps 2 and 3;
/// BRQ-04 A20, R14; D-13): active or archived, confirmed in time, flagged as
/// not confirmed for 90 days, never confirmed. Combined with the roles.
const _locale = Locale('ru');

Finder _row(String name) => find.ancestor(
  of: find.text(name),
  // The row widget is internal to the design system.
  matching: find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString() == 'KezinTableRow',
  ),
);

typedef _Status = ({
  String name,
  bool archived,
  bool flagged,
  bool neverConfirmed,
});

const _statuses = <_Status>[
  (
    name: SeededPlaces.lake,
    archived: false,
    flagged: false,
    neverConfirmed: false,
  ),
  (
    name: SeededPlaces.kokTobe,
    archived: false,
    flagged: true,
    neverConfirmed: false,
  ),
  (
    name: SeededPlaces.medeu,
    archived: false,
    flagged: true,
    neverConfirmed: true,
  ),
  (
    name: SeededPlaces.loft,
    archived: false,
    flagged: true,
    neverConfirmed: false,
  ),
  (
    name: SeededPlaces.arena,
    archived: true,
    flagged: true,
    neverConfirmed: false,
  ),
];

void main() {
  final l10n = placesL10n(_locale);

  for (final role in placesRoles) {
    testWidgets('each place row shows what its status allows to ${role.name}', (
      tester,
    ) async {
      await startPlacesEnvironment(role);
      await pumpPlaceList(tester, locale: _locale);
      final curates = placesCuratingRoles.contains(role);

      for (final status in _statuses) {
        final row = _row(status.name);
        expect(row, findsOneWidget, reason: status.name);
        Finder inRow(Finder what) => find.descendant(of: row, matching: what);

        expect(
          inRow(find.text(l10n.placeStateArchived)),
          status.archived ? findsOneWidget : findsNothing,
          reason: '${status.name}: archived label',
        );
        expect(
          inRow(find.text(l10n.placeStateActive)),
          status.archived ? findsNothing : findsOneWidget,
          reason: '${status.name}: active label',
        );
        expect(
          inRow(find.text(l10n.placeNotConfirmed90Days)),
          status.flagged ? findsOneWidget : findsNothing,
          reason: '${status.name}: the 90-day flag',
        );
        expect(
          inRow(find.text(l10n.placeNeverConfirmed)),
          status.neverConfirmed ? findsOneWidget : findsNothing,
          reason: '${status.name}: never confirmed',
        );
        expect(
          inRow(
            find.byWidgetPredicate(
              (w) =>
                  w is Text &&
                  (w.semanticsLabel?.startsWith(
                        l10n.placeConfirmedOn('').trim(),
                      ) ??
                      false),
            ),
          ),
          status.neverConfirmed ? findsNothing : findsOneWidget,
          reason: '${status.name}: the confirmation date',
        );
        expect(
          inRow(
            find.byWidgetPredicate(
              (w) =>
                  w is KezinButton &&
                  w.semanticLabel == l10n.placesArchiveSemantics(status.name),
            ),
          ),
          curates && !status.archived ? findsOneWidget : findsNothing,
          reason: '${status.name}: Archive for $role',
        );
        expect(
          inRow(
            find.byWidgetPredicate(
              (w) =>
                  w is KezinButton &&
                  w.semanticLabel == l10n.placesRestoreSemantics(status.name),
            ),
          ),
          curates && status.archived ? findsOneWidget : findsNothing,
          reason: '${status.name}: Restore for $role',
        );
      }
    });
  }

  testWidgets('the row of a venue and of a nature place show their kind', (
    tester,
  ) async {
    await startPlacesEnvironment(AdminStaffRole.moderator);
    await pumpPlaceList(tester, locale: _locale);

    expect(
      find.descendant(
        of: _row(SeededPlaces.lake),
        matching: find.text(l10n.placeKindNature),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _row(SeededPlaces.tary),
        matching: find.text(l10n.placeKindVenue),
      ),
      findsOneWidget,
    );
  });

  testWidgets('no label, column or action offers a paid placement', (
    tester,
  ) async {
    // BRQ-04 R13, BRQ-13 S6 step 4: nothing may promote or rank a place.
    await startPlacesEnvironment(AdminStaffRole.admin);
    await pumpPlaceList(tester, locale: _locale);

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => (text.data ?? '').toLowerCase())
        .join(' ');
    for (final word in const [
      'promo',
      'boost',
      'sponsor',
      'featured',
      'продвиж',
      'реклам',
      'платн',
      'оплат',
    ]) {
      expect(texts, isNot(contains(word)), reason: word);
    }
  });
}
