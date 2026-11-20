import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_created_at_filter.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps the filter row 390 wide (bottom sheet picker) in English.
Future<List<(DateTime?, DateTime?)>> _pump(
  WidgetTester tester, {
  DateTime? from,
  DateTime? to,
}) async {
  final changes = <(DateTime?, DateTime?)>[];
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: KezinTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        AdminUsersLocalizations.delegate,
      ],
      supportedLocales: AdminUsersLocalizations.supportedLocales,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: UsersCreatedAtFilter(
            from: from,
            to: to,
            today: DateTime(2026, 11, 20),
            onChanged: (from, to) => changes.add((from, to)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return changes;
}

void main() {
  testWidgets('a picked period is reported as start / end of day', (
    tester,
  ) async {
    final changes = await _pump(tester);
    expect(find.text('All dates'), findsOneWidget);
    await tester.tap(find.text('All dates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').first);
    await tester.pump();
    await tester.tap(find.text('5').first);
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(changes, [
      (DateTime(2026, 11, 2), DateTime(2026, 11, 5, 23, 59, 59, 999)),
    ]);
  });

  testWidgets('one-sided and reversed filters show as stored; clear', (
    tester,
  ) async {
    var changes = await _pump(tester, from: DateTime(2026, 11, 12));
    expect(find.text('from 11/12/2026'), findsOneWidget);
    await _pump(tester, to: DateTime(2026, 11, 12, 23, 59));
    expect(find.text('until 11/12/2026'), findsOneWidget);
    await _pump(
      tester,
      from: DateTime(2026, 11, 18),
      to: DateTime(2026, 11, 12),
    );
    expect(find.text('11/18/2026 – 11/12/2026'), findsOneWidget);

    changes = await _pump(
      tester,
      from: DateTime(2026, 11, 12),
      to: DateTime(2026, 11, 18, 23, 59, 59),
    );
    expect(find.text('11/12 – 11/18/2026'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Clear'));
    await tester.pumpAndSettle();
    expect(changes, [(null, null)]);
  });
}
