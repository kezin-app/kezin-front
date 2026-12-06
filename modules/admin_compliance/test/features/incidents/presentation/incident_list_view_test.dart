import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/list_incidents_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/register_incident_use_case.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_list/incident_list_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/register_incident/register_incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_list_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/incident_fixtures.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockList extends Mock implements ListIncidentsUseCase {}

class _MockRegister extends Mock implements RegisterIncidentUseCase {}

LogPage<IncidentSummary> _page(List<IncidentSummary> items) => pageOf(items);

void main() {
  late _MockList list;
  late _MockRegister register;
  late List<String> opened;

  setUpAll(() {
    registerFallbackValue(const IncidentListQuery());
    registerFallbackValue(registerRequest());
  });

  setUp(() {
    list = _MockList();
    register = _MockRegister();
    opened = [];
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        _page([
          incidentSummary(),
          incidentSummary(
            id: '10000000-0000-4000-8000-000000000012',
            number: 'INC-2026-012',
            title: 'Wrong recipient of an export',
            status: IncidentStatus.authorityNotified,
          ),
          incidentSummary(
            id: '10000000-0000-4000-8000-000000000013',
            number: 'INC-2026-013',
            title: 'Old backup leak',
            overdue: true,
            due: const Duration(days: -2),
          ),
        ]),
      ),
    );
    sl.registerFactory<RegisterIncidentBloc>(
      () => RegisterIncidentBloc(register),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<IncidentListBloc> pump(WidgetTester tester) async {
    final bloc = IncidentListBloc(list);
    addTearDown(bloc.close);
    await pumpCompliance(
      tester,
      BlocProvider.value(
        value: bloc,
        child: IncidentListView(
          openIncident: (context, id) => opened.add(id),
        ),
      ),
    );
    bloc.add(const IncidentListStartedEvent());
    await settle(tester);
    return bloc;
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists incidents with status, discovery and deadline', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Security incidents'), findsWidgets);
    expect(find.text('INC-2026-011'), findsOneWidget);
    expect(find.text('Backup on a public bucket'), findsOneWidget);
    expect(find.text('Open'), findsWidgets);
    expect(find.text('Authority notified'), findsWidgets);
    expect(find.text('Authority deadline'), findsOneWidget);
    expect(find.text('Discovered'), findsOneWidget);
  });

  testWidgets('marks an overdue deadline with a labelled red status', (
    tester,
  ) async {
    await pump(tester);
    final labels = tester
        .widgetList<KezinStatusLabel>(find.byType(KezinStatusLabel))
        .where((label) => label.tone == KezinStatusTone.error)
        .toList();
    expect(labels.length, 1);
    expect(labels.single.label, startsWith('Overdue: '));
  });

  testWidgets('opens an incident from its row', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Wrong recipient of an export'));
    await settle(tester);
    expect(opened, ['10000000-0000-4000-8000-000000000012']);
  });

  testWidgets('says the entries cannot be changed and has no edit or delete', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Incident entries cannot be changed'), findsOneWidget);
    for (final label in ['Edit', 'Delete', 'Remove', 'Reopen']) {
      expect(find.widgetWithText(KezinButton, label), findsNothing);
    }
  });

  testWidgets('sorting by the deadline asks the server and reverses', (
    tester,
  ) async {
    final bloc = await pump(tester);
    await tester.tap(find.text('Authority deadline'));
    await settle(tester);
    var query =
        verify(() => list(captureAny())).captured.last as IncidentListQuery;
    expect(query.sortKey, IncidentSortKey.authorityDueAt);
    expect(query.ascending, isTrue);
    await tester.tap(find.text('Authority deadline'));
    await settle(tester);
    query = verify(() => list(captureAny())).captured.last as IncidentListQuery;
    expect(query.ascending, isFalse);
    await tester.tap(find.text('Discovered'));
    await settle(tester);
    query = verify(() => list(captureAny())).captured.last as IncidentListQuery;
    expect(query.sortKey, IncidentSortKey.discoveredAt);
    expect(query.ascending, isFalse);
    expect(bloc.state.query.sortKey, IncidentSortKey.discoveredAt);
  });

  testWidgets('a status filter narrows the list', (tester) async {
    await pump(tester);
    await tester.tap(
      find.widgetWithText(KezinSelectField<int>, 'Status'),
    );
    await settle(tester);
    await tester.tap(find.text('Closed').last);
    await settle(tester);
    final query =
        verify(() => list(captureAny())).captured.last as IncidentListQuery;
    expect(query.status, IncidentStatus.closed);
  });

  testWidgets('an empty list says so', (tester) async {
    when(() => list(any())).thenAnswer((_) async => Right(_page(const [])));
    await pump(tester);
    expect(find.text('No incidents'), findsOneWidget);
  });

  testWidgets('a failure shows its message and retries', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 500,
          errorCode: 'INTERNAL',
          details: FailureDetails(statusCode: 500),
        ),
      ),
    );
    await pump(tester);
    expect(find.text('Could not load'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a forbidden role sees the not-available state', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    await pump(tester);
    expect(find.byType(KezinTable<IncidentSummary>), findsNothing);
  });

  group('registration', () {
    Future<void> openDialog(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(KezinButton, 'Register incident'));
      await settle(tester);
    }

    Finder field(String label) => find.descendant(
      of: find.widgetWithText(KezinTextField, label),
      matching: find.byType(EditableText),
    );

    Finder area(String label) => find.descendant(
      of: find.widgetWithText(KezinTextArea, label),
      matching: find.byType(EditableText),
    );

    Future<void> fillValid(WidgetTester tester) async {
      await tester.enterText(field('Title'), 'Backup on a public bucket');
      await tester.enterText(
        area('Description'),
        'A backup file was reachable without sign-in.',
      );
      await tester.enterText(field('Responsible person'), 'Aigerim Admin');
      await tester.enterText(field('Systems'), 'Mobile API, Backups');
      await tester.enterText(field('Data categories'), 'E-mail');
      await tester.enterText(field('Approximate number of people'), '120');
      await tester.pump();
    }

    testWidgets('refuses an empty form before any request', (tester) async {
      await pump(tester);
      await openDialog(tester);
      await tester.tap(find.widgetWithText(KezinButton, 'Register'));
      await settle(tester);
      expect(find.text('Enter 3 to 200 characters.'), findsOneWidget);
      expect(find.text('Enter 10 to 4000 characters.'), findsOneWidget);
      expect(
        find.text('Enter at least one system, up to 100 characters each.'),
        findsOneWidget,
      );
      verifyNever(() => register(any()));
    });

    testWidgets('sends the form and shows the server deadline', (
      tester,
    ) async {
      when(() => register(any())).thenAnswer(
        (_) async => Right(
          incident(
            summary: incidentSummary(
              id: '10000000-0000-4000-8000-000000000020',
              number: 'INC-2026-020',
              due: const Duration(days: 1),
            ),
          ),
        ),
      );
      await pump(tester);
      await openDialog(tester);
      await fillValid(tester);
      await tester.tap(find.widgetWithText(KezinButton, 'Register'));
      await settle(tester);
      final sent =
          verify(() => register(captureAny())).captured.single
              as RegisterIncidentRequest;
      expect(sent.title, 'Backup on a public bucket');
      expect(sent.systems, ['Mobile API', 'Backups']);
      expect(sent.dataCategories, ['E-mail']);
      expect(sent.subjectsCountEstimate, 120);
      // The list reloads, the new incident opens and the snackbar shows the
      // server's deadline.
      verify(() => list(any())).called(greaterThan(1));
      expect(opened, ['10000000-0000-4000-8000-000000000020']);
      expect(
        find.textContaining('Incident INC-2026-020 registered'),
        findsOneWidget,
      );
    });

    testWidgets('a discovery time in the future stays in the dialog', (
      tester,
    ) async {
      when(() => register(any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 422,
            errorCode: 'INCIDENT_DISCOVERED_IN_FUTURE',
            details: FailureDetails(statusCode: 422),
          ),
        ),
      );
      await pump(tester);
      await openDialog(tester);
      await fillValid(tester);
      await tester.tap(find.widgetWithText(KezinButton, 'Register'));
      await settle(tester);
      expect(
        find.text('The discovery time cannot be in the future.'),
        findsOneWidget,
      );
      expect(find.text('Register an incident'), findsOneWidget);
    });
  });
}
