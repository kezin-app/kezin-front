import 'dart:ui';

import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('kk');
    await initializeDateFormatting('ru');
  });

  EventFormatter formatterFor(String language) =>
      EventFormatter(lookupAdminEventsLocalizations(Locale(language)));

  test('a count is grouped as the interface language writes it', () {
    expect(formatterFor('en').count(12345), '12,345');
    expect(formatterFor('ru').count(12345), isNot('12,345'));
    expect(formatterFor('kk').count(12345), isNot('12,345'));
    expect(formatterFor('kk').count(7), '7');
  });

  test('a date follows the interface language', () {
    final day = DateTime.utc(2026, 12, 1, 12);
    final en = formatterFor('en').date(day);
    expect(formatterFor('ru').date(day), isNot(en));
    expect(formatterFor('kk').date(day), isNot(en));
  });
}
