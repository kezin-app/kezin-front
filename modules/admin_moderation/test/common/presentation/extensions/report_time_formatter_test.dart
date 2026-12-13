import 'package:admin_moderation/gen/l10n/admin_moderation_localizations_en.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_time_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final l10n = AdminModerationLocalizationsEn();
  final now = DateTime.utc(2026, 12, 13, 10);
  final formatter = ReportTimeFormatter(l10n: l10n, now: now);

  test('a finished case says "Was due" only for a date that has passed', () {
    final passed = formatter.pastDeadline(
      now.subtract(const Duration(days: 1)),
    );
    final ahead = formatter.pastDeadline(now.add(const Duration(days: 20)));

    expect(passed.relativeLabel, 'Was due');
    expect(ahead.relativeLabel, 'Deadline');
  });
}
