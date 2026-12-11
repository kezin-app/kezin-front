import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';
import 'package:admin_moderation/src/features/queue/presentation/extensions/queue_row_mapper.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../helpers/queue_fixtures.dart';

void main() {
  late QueueRowMapper mapper;

  setUpAll(() => initializeDateFormatting('en'));

  setUp(() async {
    final l10n = await AdminModerationLocalizations.delegate.load(
      const Locale('en'),
    );
    mapper = QueueRowMapper(l10n: l10n, now: fixtureNow);
  });

  test('writes the distance to a deadline in the largest whole unit', () {
    expect(
      mapper.relative(fixtureNow.add(const Duration(days: 3))),
      'in 3 days',
    );
    expect(
      mapper.relative(fixtureNow.add(const Duration(days: 1))),
      'in 1 day',
    );
    expect(
      mapper.relative(fixtureNow.add(const Duration(hours: 5))),
      'in 5 hours',
    );
    expect(
      mapper.relative(fixtureNow.add(const Duration(minutes: 20))),
      'in 20 minutes',
    );
    expect(
      mapper.relative(fixtureNow.add(const Duration(seconds: 10))),
      'in 1 minute',
    );
    expect(
      mapper.relative(fixtureNow.subtract(const Duration(days: 2))),
      '2 days overdue',
    );
    expect(
      mapper.relative(fixtureNow.subtract(const Duration(hours: 3))),
      '3 hours overdue',
    );
  });

  test(
    "an overdue item is red-marked, the legal deadline is the server's",
    () {
      final row = mapper.row(
        queueItem('1', legalIn: const Duration(days: -2), overdue: true),
      );
      expect(row.isOverdue, isTrue);
      expect(row.legalDeadline.tone, KezinDeadlineTone.overdue);
      expect(row.legalDeadline.markerLabel, 'Overdue');
      expect(row.legalDeadline.relativeLabel, '2 days overdue');
    },
  );

  test('the 80 % marker follows deadline_alerted_at, not the clock', () {
    final alerted = mapper.row(queueItem('1', alerted: true));
    expect(alerted.legalDeadline.tone, KezinDeadlineTone.alerted);
    expect(alerted.legalDeadline.markerLabel, '80 % of the time used');

    final plain = mapper.row(queueItem('2'));
    expect(plain.legalDeadline.tone, KezinDeadlineTone.normal);
    expect(plain.legalDeadline.markerLabel, isNull);
    expect(plain.isOverdue, isFalse);
  });

  test('a target deadline shows without a marker, none shows null', () {
    expect(
      mapper
          .row(queueItem('1', targetIn: const Duration(hours: 2)))
          .targetDeadline
          ?.relativeLabel,
      'in 2 hours',
    );
    expect(mapper.row(queueItem('2')).targetDeadline, isNull);
  });

  test('a group has no case number and says how many reports', () {
    final row = mapper.row(
      queueItem(
        '1',
        itemKind: QueueItemKind.caseGroup,
        reportsCount: 4,
        severity: null,
        category: null,
      ),
    );
    expect(row.caseNumberLabel, 'No case number');
    expect(row.itemKindLabel, 'Case group');
    expect(row.reportsLabel, '4 reports');
    expect(row.severityLabel, 'Not set');
    expect(row.categoryLabel, 'No category');
    expect(row.assigneeLabel, 'Unassigned');
  });

  test('labels a category by its code', () {
    expect(
      mapper.row(queueItem('1')).categoryLabel,
      'R3 · Sexual content or solicitation',
    );
    expect(mapper.row(queueItem('1', category: 'x9')).categoryLabel, 'X9');
  });
}
