import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:admin_compliance/src/features/access_log/domain/usecases/list_access_log_use_case.dart';
import 'package:admin_compliance/src/features/access_log/presentation/blocs/access_log/access_log_bloc.dart';
import 'package:admin_compliance/src/features/access_log/presentation/widgets/access_log_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockList extends Mock implements ListAccessLogUseCase {}

void main() {
  late _MockList list;

  setUpAll(() => registerFallbackValue(const ListAccessLogParams()));

  setUp(() {
    list = _MockList();
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        pageOf([
          accessEntry(),
          accessEntry(
            id: 'access-2',
            kind: AccessKind.dataExport,
            actor: emergencyActor,
          ),
          accessEntry(id: 'access-3', kind: AccessKind.csvExport, reason: null),
        ]),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    final bloc = AccessLogBloc(list);
    addTearDown(bloc.close);
    await pumpCompliance(
      tester,
      BlocProvider.value(value: bloc, child: const AccessLogView()),
    );
    bloc.add(const AccessLogStartedEvent());
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists actor, time, object and reason of every access', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Full profile view'), findsOneWidget);
    expect(find.text('Data export'), findsWidgets);
    expect(find.text('CSV export'), findsWidgets);
    // The name over the role, the object's type over its id.
    expect(find.text('Aigerim Admin'), findsWidgets);
    expect(find.text('Admin'), findsWidgets);
    expect(
      find.text('Handling a data-subject request'),
      findsNWidgets(2),
    );
    expect(
      find.text('b0000000-0000-4000-8000-000000000001'),
      findsWidgets,
    );
    // An entry with no reason says so.
    expect(find.text('None'), findsOneWidget);
  });

  testWidgets('states the 12-month removal and that reading is logged', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Entries are removed after 12 months'), findsOneWidget);
    expect(
      find.textContaining('Reading this log is itself logged'),
      findsOneWidget,
    );
    expect(find.text('Removed on'), findsOneWidget);
  });

  testWidgets('has no edit or delete control', (tester) async {
    await pump(tester);
    for (final label in ['Edit', 'Delete', 'Remove']) {
      expect(find.widgetWithText(KezinButton, label), findsNothing);
    }
  });

  testWidgets('filters by kind', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await settle(tester);
    expect(find.text('Kind of access'), findsOneWidget);
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await settle(tester);
    final last =
        verify(() => list(captureAny())).captured.last as ListAccessLogParams;
    expect(last.filter.kind, isNull);
  });

  testWidgets('an identifier that is not a UUID is not applied', (
    tester,
  ) async {
    await pump(tester);
    clearInteractions(list);
    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await settle(tester);
    await tester.enterText(find.widgetWithText(KezinTextField, 'Actor'), 'bob');
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await settle(tester);
    expect(find.text('Enter a valid identifier (UUID).'), findsOneWidget);
    verifyNever(() => list(any()));
  });

  testWidgets('a moderator (403) sees the not available state, no data', (
    tester,
  ) async {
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
    expect(find.byType(KezinStateView), findsOneWidget);
    expect(find.text('Full profile view'), findsNothing);
  });

  testWidgets('the empty state', (tester) async {
    when(() => list(any())).thenAnswer((_) async => Right(pageOf([])));
    await pump(tester);
    expect(find.text('No entries yet'), findsOneWidget);
  });
}
