import 'package:admin_places/admin_places.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/places_ui_harness.dart';

/// Which role sees what on the place form (BRQ-13 4.2, S6 steps 1 to 4, R11;
/// BRQ-04 R13; decisions 205-2 and 205-3: Support is read-only, Moderator,
/// Admin and Super admin curate), for a place of each kind and status and for
/// a new place. Run in Russian.
const _locale = Locale('ru');

/// What the form of one place offers to a role.
class _FormCase {
  const _FormCase(
    this.name, {
    required this.placeId,
    required this.venue,
    required this.archived,
  });

  final String name;
  final String placeId;
  final bool venue;
  final bool archived;

  /// Whether [role] may change this place: Support never, nobody an archived
  /// place (BRQ-04 A20; 205-2: it is restored from the list).
  bool editableBy(AdminStaffRole role) =>
      placesCuratingRoles.contains(role) && !archived;
}

const _cases = [
  _FormCase(
    'an active nature place',
    placeId: SeededPlaces.lakeId,
    venue: false,
    archived: false,
  ),
  _FormCase(
    'an active venue',
    placeId: SeededPlaces.taryId,
    venue: true,
    archived: false,
  ),
  _FormCase(
    'an archived venue',
    placeId: SeededPlaces.arenaId,
    venue: true,
    archived: true,
  ),
];

List<ShownWhen<AdminStaffRole>> _rules(
  AdminPlacesLocalizations l10n,
  _FormCase form,
) {
  final editable = {
    for (final role in placesRoles)
      if (form.editableBy(role)) role,
  };
  const nobody = <AdminStaffRole>{};
  return [
    ShownWhen(
      'the Back to places button',
      brq: 'BRQ-13 S6',
      when: placesRoles.toSet(),
      finder: () => buttonLabeled(l10n.placeFormBack),
    ),
    ShownWhen(
      'the Edit place title',
      brq: 'BRQ-13 S6 step 1',
      when: placesRoles.toSet(),
      finder: () => find.text(l10n.placeFormEditTitle),
    ),
    ShownWhen(
      'the read-only notice for a role that cannot curate',
      brq: 'BRQ-13 4.2 (Support reads)',
      when: {AdminStaffRole.support},
      finder: () => find.text(l10n.placeFormReadOnlyRole),
    ),
    ShownWhen(
      'the archived notice',
      brq: 'BRQ-13 S6 step 3; BRQ-04 A20',
      when: form.archived ? placesCuratingRoles : nobody,
      finder: () => find.text(l10n.placeFormArchivedNotice),
    ),
    ShownWhen(
      'the confirmation notice',
      brq: 'BRQ-13 S6 step 2',
      when: editable,
      finder: () => find.text(l10n.placeFormConfirmationNotice),
    ),
    ShownWhen(
      'the Save button',
      brq: 'BRQ-13 4.2, S6 step 1; R11',
      when: editable,
      finder: () => buttonLabeled(l10n.placeFormSave),
    ),
    ShownWhen(
      'the "Information is still correct" button',
      brq: 'BRQ-13 S6 step 2',
      when: editable,
      finder: () => buttonLabeled(l10n.placeFormConfirm),
    ),
    ShownWhen(
      'the Cancel button',
      brq: 'BRQ-13 S6 step 1',
      when: editable,
      finder: () => buttonLabeled(l10n.placesCancel),
    ),
    ShownWhen(
      'the Choose on the map button',
      brq: 'BRQ-13 S6 step 1',
      when: editable,
      finder: () => buttonLabeled(l10n.placeFormChooseOnMap),
    ),
    ShownWhen(
      'the photo upload area',
      brq: 'BRQ-13 S6 step 1; BRQ-04 S7',
      when: editable,
      finder: () => buttonLabeled(l10n.placeFormPhotoChoose),
    ),
    ShownWhen(
      'the weekly hours of a venue',
      brq: 'BRQ-13 S6 step 1',
      when: form.venue ? placesRoles.toSet() : nobody,
      finder: () => find.text(l10n.placeFormSectionHours),
    ),
    ShownWhen(
      'the access rules of a nature place',
      brq: 'BRQ-13 S6 step 1',
      when: form.venue ? nobody : placesRoles.toSet(),
      finder: () => find.text(l10n.placeFormSectionAccess),
    ),
    ShownWhen(
      'the Add interval buttons of a venue',
      brq: 'BRQ-13 S6 step 1',
      when: form.venue ? editable : nobody,
      finder: () => buttonLabeled(l10n.placeFormAddInterval),
    ),
    ShownWhen(
      'the Add exception button of a venue',
      brq: 'BRQ-13 S6 step 1',
      when: form.venue ? editable : nobody,
      finder: () => buttonLabeled(l10n.placeFormAddException),
    ),
  ];
}

void main() {
  final l10n = placesL10n(_locale);

  for (final form in _cases) {
    for (final role in placesRoles) {
      testWidgets('${form.name}: what ${role.name} sees', (tester) async {
        await startPlacesEnvironment(role);
        await pumpPlaceForm(tester, placeId: form.placeId, locale: _locale);

        expectShownWhen(_rules(l10n, form), role);
        expect(
          find.byType(AdminNotAvailableState),
          findsNothing,
          reason: 'every role may open an existing place',
        );
      });
    }
  }

  for (final role in placesRoles) {
    testWidgets('a new place: what ${role.name} sees', (tester) async {
      await startPlacesEnvironment(role);
      await pumpPlaceForm(tester, placeId: 'new', locale: _locale);

      if (!placesCuratingRoles.contains(role)) {
        // Support may not add a place: nothing is read for it.
        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(find.text(l10n.placeFormAddTitle), findsNothing);
        expect(buttonLabeled(l10n.placeFormSave), findsNothing);
        expect(FakeCallControl.instance.calls(PlaceOps.cities), 0);
        expect(FakeCallControl.instance.calls(PlaceOps.get), 0);
        return;
      }
      expect(find.text(l10n.placeFormAddTitle), findsOneWidget);
      expect(find.text(l10n.placeFormEditTitle), findsNothing);
      expect(buttonLabeled(l10n.placeFormSave), findsOneWidget);
      expect(buttonLabeled(l10n.placesCancel), findsOneWidget);
      // There is nothing to confirm on a place that does not exist yet.
      expect(buttonLabeled(l10n.placeFormConfirm), findsNothing);
      expect(find.text(l10n.placeFormSectionAccess), findsOneWidget);
    });
  }

  for (final role in placesRoles) {
    testWidgets(
      'a 403 on the form is the not-available state for ${role.name}',
      (tester) async {
        await startPlacesEnvironment(role);
        FakeCallControl.instance.failNext(
          PlaceOps.get,
          statusCode: 403,
          errorCode: 'FORBIDDEN',
        );
        await pumpPlaceForm(
          tester,
          placeId: SeededPlaces.lakeId,
          locale: _locale,
        );

        expect(find.byType(AdminNotAvailableState), findsOneWidget);
        expect(buttonLabeled(l10n.placeFormSave), findsNothing);
      },
    );
  }

  for (final (role, placeId) in [
    (AdminStaffRole.support, SeededPlaces.lakeId),
    (AdminStaffRole.moderator, SeededPlaces.arenaId),
  ]) {
    testWidgets('every field is read-only for ${role.name} on $placeId', (
      tester,
    ) async {
      await startPlacesEnvironment(role);
      await pumpPlaceForm(tester, placeId: placeId, locale: _locale);

      final fields = tester.widgetList<KezinTextField>(
        find.byType(KezinTextField),
      );
      expect(fields, isNotEmpty);
      for (final field in fields) {
        expect(
          field.availability,
          KezinFieldAvailability.readOnly,
          reason: field.label,
        );
      }
    });
  }

  testWidgets('the form offers no paid placement, promotion or ranking', (
    tester,
  ) async {
    // BRQ-04 R13, BRQ-13 S6 step 4.
    await startPlacesEnvironment(AdminStaffRole.admin);
    await pumpPlaceForm(tester, placeId: SeededPlaces.taryId, locale: _locale);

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
      'приоритет',
    ]) {
      expect(texts, isNot(contains(word)), reason: word);
    }
  });
}
