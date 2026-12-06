import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _labels = KezinAttendanceTableLabels(
  tableLabel: 'Attendance of the event',
  personColumn: 'Person',
  recordColumn: 'Record',
  methodsColumn: 'Methods',
  createdByColumn: 'Created by',
  createdAtColumn: 'Created',
  correctionsColumn: 'Corrections',
  emptyValue: '-',
  noCorrections: 'No corrections',
  actionsColumn: 'Actions',
);

KezinAttendanceRow _author() => const KezinAttendanceRow(
  id: 'author',
  personLabel: 'Aigerim S.',
  recordLabel: 'Recorded',
  hasRecord: true,
  methodsLabel: 'Author',
  createdByLabel: 'Automatic',
  createdAtLabel: '1 Dec, 12:00',
  lockedLabel: 'Automatic record, read-only',
);

KezinAttendanceRow _participant(
  String id, {
  bool record = false,
  List<KezinAttendanceCorrectionLine> corrections = const [],
  List<Widget> actions = const [],
}) => KezinAttendanceRow(
  id: id,
  personLabel: 'Person $id',
  recordLabel: record ? 'Recorded' : 'No record',
  hasRecord: record,
  methodsLabel: record ? 'QR code, Check-off' : null,
  createdByLabel: record ? 'Organizer' : null,
  createdAtLabel: record ? '1 Dec, 13:00' : null,
  corrections: corrections,
  actions: actions,
);

Future<void> _pump(
  WidgetTester tester,
  List<KezinAttendanceRow> rows, {
  KezinAttendanceTableLabels labels = _labels,
  bool loading = false,
  KezinTableMessage? error,
}) => pumpProduct(
  tester,
  SizedBox(
    height: 800,
    child: KezinAttendanceTable(
      rows: rows,
      labels: labels,
      empty: const KezinTableMessage(title: 'No participants'),
      loading: loading,
      error: error,
    ),
  ),
  width: 1400,
  locale: const Locale('en'),
);

void main() {
  usePackageAssets();

  testWidgets('lists the author first, then every participant', (tester) async {
    await _pump(tester, [_author(), _participant('a', record: true)]);

    expect(find.text('Aigerim S.'), findsOneWidget);
    expect(find.text('Person a'), findsOneWidget);
    expect(find.text('QR code, Check-off'), findsOneWidget);
    expect(find.text('Organizer'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Aigerim S.')).dy,
      lessThan(tester.getTopLeft(find.text('Person a')).dy),
    );
  });

  testWidgets(
    "the Organizer's automatic record is locked and has no control",
    (
      tester,
    ) async {
      await _pump(tester, [_author()]);

      expect(find.text('Automatic record, read-only'), findsOneWidget);
      expect(find.byType(KezinButton), findsNothing);
    },
  );

  testWidgets('a participant without a record says so with dashes', (
    tester,
  ) async {
    await _pump(tester, [_participant('b')]);

    expect(find.text('No record'), findsOneWidget);
    expect(find.text('-'), findsNWidgets(3));
    expect(find.text('No corrections'), findsOneWidget);
  });

  testWidgets('earlier corrections show action, actor, time and reason', (
    tester,
  ) async {
    await _pump(tester, [
      _participant(
        'c',
        corrections: const [
          KezinAttendanceCorrectionLine(
            actionLabel: 'Added',
            actorLabel: 'Moderator Dana',
            timeLabel: '3 Dec, 10:00',
            reasonLabel: 'The Organizer confirmed by message.',
            caseLabel: 'Case C-2026-0100',
          ),
          KezinAttendanceCorrectionLine(
            actionLabel: 'Removed',
            actorLabel: 'Admin Marat',
            timeLabel: '4 Dec, 11:00',
          ),
        ],
      ),
    ]);

    expect(find.text('Added · Moderator Dana · 3 Dec, 10:00'), findsOneWidget);
    expect(find.text('The Organizer confirmed by message.'), findsOneWidget);
    expect(find.text('Case C-2026-0100'), findsOneWidget);
    expect(find.text('Removed · Admin Marat · 4 Dec, 11:00'), findsOneWidget);
    expect(find.text('No corrections'), findsNothing);
  });

  testWidgets('a row shows its own controls in the actions column', (
    tester,
  ) async {
    await _pump(tester, [
      _participant(
        'd',
        actions: [
          KezinButton(
            label: 'Add record',
            size: KezinButtonSize.small,
            expand: false,
            onPressed: () {},
          ),
        ],
      ),
    ]);

    expect(find.text('Actions'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Add record'), findsOneWidget);
  });

  testWidgets('a read-only tab has no actions column', (tester) async {
    await _pump(
      tester,
      [_author(), _participant('e')],
      labels: const KezinAttendanceTableLabels(
        tableLabel: 'Attendance of the event',
        personColumn: 'Person',
        recordColumn: 'Record',
        methodsColumn: 'Methods',
        createdByColumn: 'Created by',
        createdAtColumn: 'Created',
        correctionsColumn: 'Corrections',
        emptyValue: '-',
        noCorrections: 'No corrections',
      ),
    );

    expect(find.text('Actions'), findsNothing);
    // The Organizer's record is still marked locked, under its status.
    expect(find.text('Automatic record, read-only'), findsOneWidget);
  });

  testWidgets('the table is one named semantics container', (tester) async {
    await _pump(tester, [_author()]);

    expect(
      find.bySemanticsLabel('Attendance of the event'),
      findsWidgets,
    );
  });

  testWidgets("empty and error states are the table's own", (tester) async {
    await _pump(tester, const []);
    expect(find.text('No participants'), findsOneWidget);

    await _pump(
      tester,
      const [],
      error: const KezinTableMessage(title: 'Attendance did not load'),
    );
    expect(find.text('Attendance did not load'), findsOneWidget);
  });
}
