import 'package:admin_events/admin_events.dart';
import 'package:admin_events/src/features/events/domain/entities/staff_event.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_labels_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The restriction fact names only what the Organizer set.
void main() {
  final l10n = lookupAdminEventsLocalizations(const Locale('en'));

  String label({
    int? min,
    int? max,
    EventGender? gender,
    String justification = '',
  }) => EventAgeGenderRestriction(
    ageMin: min,
    ageMax: max,
    gender: gender,
    justification: justification,
  ).label(l10n);

  test('no age limit leaves the age out', () {
    expect(
      label(gender: EventGender.female, justification: 'Comfort'),
      'gender: Women; reason: Comfort',
    );
  });

  test('one or both age limits', () {
    expect(label(min: 25), 'Age: from 25');
    expect(label(max: 40), 'Age: up to 40');
    expect(label(min: 25, max: 40), 'Age: 25 to 40');
  });

  test('nothing set shows the dash', () {
    expect(label(), l10n.eventsEmptyValue);
  });
}
