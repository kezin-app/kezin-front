import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_incident_use_case.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident/incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/incident_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockGet extends Mock implements GetIncidentUseCase {}

void main() {
  late _MockGet get;

  setUp(() => get = _MockGet());

  Future<void> pump(WidgetTester tester, Incident value) async {
    when(() => get(any())).thenAnswer((_) async => Right(value));
    final bloc = IncidentBloc(get);
    addTearDown(bloc.close);
    await pumpCompliance(
      tester,
      BlocProvider.value(value: bloc, child: const IncidentView()),
    );
    bloc.add(IncidentStartedEvent(value.incidentId));
    await settle(tester);
  }

  // A malformed id is refused as invalid, an unknown one as missing.
  for (final (status, code) in [
    (404, 'INCIDENT_NOT_FOUND'),
    (422, 'VALIDATION_FAILED'),
  ]) {
    testWidgets('$code offers the way back to the incidents, no retry', (
      tester,
    ) async {
      when(() => get(any())).thenAnswer(
        (_) async => Left(
          AdminApiFailure(
            source: 'test',
            statusCode: status,
            errorCode: code,
            details: FailureDetails(statusCode: status),
          ),
        ),
      );
      final bloc = IncidentBloc(get);
      addTearDown(bloc.close);
      await pumpCompliance(
        tester,
        BlocProvider.value(value: bloc, child: const IncidentView()),
      );
      bloc.add(const IncidentStartedEvent('not-an-id'));
      await settle(tester);

      expect(find.text('Incident not found'), findsOneWidget);
      expect(
        find.widgetWithText(KezinButton, 'Back to incidents'),
        findsOneWidget,
      );
      expect(find.widgetWithText(KezinButton, 'Try again'), findsNothing);
    });
  }

  testWidgets('shows the facts and the server deadline', (tester) async {
    await pump(tester, incident());
    expect(
      find.text('INC-2026-011: Backup on a public bucket'),
      findsOneWidget,
    );
    expect(find.text('Mobile API, Backups'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Authority deadline'), findsOneWidget);
    expect(find.text('Customer e-mails could be read.'), findsOneWidget);
    expect(find.byType(KezinBanner), findsNothing);
  });

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester, incident(consequences: 'Customer e-mails leaked.'));
    await expectMeetsWcagAa(tester);
    // The facts stay selectable without being 20 px tap targets.
    expect(
      find.ancestor(
        of: find.text('Customer e-mails leaked.'),
        matching: find.byType(SelectionArea),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an overdue deadline is a red banner', (tester) async {
    await pump(
      tester,
      incident(
        summary: incidentSummary(overdue: true, due: const Duration(days: -1)),
      ),
    );
    expect(find.text('The authority deadline has passed'), findsOneWidget);
    expect(
      tester.widget<KezinBanner>(find.byType(KezinBanner)).tone,
      KezinBannerTone.error,
    );
  });

  testWidgets('75 % without the authority notified is a warning', (
    tester,
  ) async {
    await pump(
      tester,
      incident(alerted75At: DateTime.utc(2026, 12, 1, 8)),
    );
    expect(find.text('Over 75 % of the time has passed'), findsOneWidget);
    expect(
      tester.widget<KezinBanner>(find.byType(KezinBanner)).tone,
      KezinBannerTone.warning,
    );
  });

  testWidgets('no banner once the authority was notified', (tester) async {
    await pump(
      tester,
      incident(
        alerted75At: DateTime.utc(2026, 12, 1, 8),
        authorityNotifiedAt: DateTime.utc(2026, 12, 1, 9),
      ),
    );
    expect(find.byType(KezinBanner), findsNothing);
  });

  testWidgets('has no edit, reopen or delete control', (tester) async {
    await pump(tester, incident());
    for (final label in ['Edit', 'Reopen', 'Delete', 'Remove']) {
      expect(find.widgetWithText(KezinButton, label), findsNothing);
    }
  });
}
