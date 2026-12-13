import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_filter.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/get_action_log_entry_use_case.dart';
import 'package:admin_compliance/src/features/action_log/domain/usecases/list_action_log_use_case.dart';
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log/action_log_bloc.dart';
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log_entry/action_log_entry_bloc.dart';
import 'package:admin_compliance/src/features/action_log/presentation/widgets/action_log_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockList extends Mock implements ListActionLogUseCase {}

class _MockGet extends Mock implements GetActionLogEntryUseCase {}

void main() {
  late _MockList list;
  late _MockGet get;

  setUpAll(() => registerFallbackValue(const ListActionLogParams()));

  setUp(() {
    list = _MockList();
    get = _MockGet();
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        pageOf([
          actionEntry(),
          actionEntry(
            id: 'entry-2',
            actor: emergencyActor,
            action: 'users.account.suspended',
          ),
        ]),
      ),
    );
    when(() => get(any())).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as String;
      return Right(actionEntry(id: id));
    });
    sl.registerFactory<ActionLogEntryBloc>(() => ActionLogEntryBloc(get));
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> pump(WidgetTester tester) async {
    final bloc = ActionLogBloc(list);
    addTearDown(bloc.close);
    await pumpCompliance(
      tester,
      BlocProvider.value(value: bloc, child: const ActionLogView()),
    );
    bloc.add(const ActionLogStartedEvent());
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists the entries with actor, action, module and object', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Action log'), findsWidgets);
    // The name over the role.
    expect(find.text('Aigerim Admin'), findsOneWidget);
    expect(find.text('Admin'), findsWidgets);
    // Known codes by name, an unknown one as the server wrote it.
    expect(find.text('Automatic moderation action'), findsOneWidget);
    expect(find.text('users.account.suspended'), findsOneWidget);
    expect(find.text('Moderation'), findsWidgets);
    expect(find.text('Case'), findsWidgets);
  });

  testWidgets('marks the emergency admin account', (tester) async {
    await pump(tester);
    expect(find.text('Emergency admin'), findsOneWidget);
    expect(find.byType(KezinStatusLabel), findsOneWidget);
    expect(find.text('Emergency'), findsOneWidget);
  });

  testWidgets('says the entries cannot be edited and has no edit or delete', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Entries cannot be edited or deleted'), findsOneWidget);
    for (final label in ['Edit', 'Delete', 'Remove', 'Change']) {
      expect(
        find.widgetWithText(KezinButton, label),
        findsNothing,
        reason: label,
      );
    }
    expect(find.byType(KezinIconButton), findsNothing);
  });

  testWidgets('opening an entry shows its details and chain hash', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Details').first);
    await settle(tester);
    verify(() => get('entry-1')).called(1);
    expect(find.text('Action entry'), findsOneWidget);
    expect(find.text('Chain hash'), findsOneWidget);
    expect(find.text('abcdef0123456789'), findsOneWidget);
    expect(find.textContaining('"sequence": 1'), findsOneWidget);
    expect(find.text('Repeated spam'), findsOneWidget);
    // The dialog only reads: its one action closes it.
    expect(find.widgetWithText(KezinButton, 'Close'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Delete'), findsNothing);
  });

  testWidgets('a failed read of the entry shows its message', (tester) async {
    when(() => get(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 404,
          errorCode: 'AUDIT_ENTRY_NOT_FOUND',
          details: FailureDetails(statusCode: 404),
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Details').first);
    await settle(tester);
    expect(find.text('This entry no longer exists.'), findsOneWidget);
  });

  testWidgets('the emergency filter asks for emergency sessions only', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await settle(tester);
    await tester.tap(find.text('Emergency admin only'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await settle(tester);
    final captured = verify(() => list(captureAny())).captured;
    final last = captured.last as ListActionLogParams;
    expect(last.filter.emergencyOnly, isTrue);
    expect(last.page, 1);
  });

  testWidgets('filters by actor, action, module, object, case and time', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await settle(tester);
    const uuid = 'c0000000-0000-4000-8000-000000000412';
    await tester.enterText(find.widgetWithText(KezinTextField, 'Actor'), uuid);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Action'),
      'reports.case',
    );
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Module'),
      'reports',
    );
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Object type'),
      'report_case',
    );
    await tester.enterText(find.widgetWithText(KezinTextField, 'Case'), uuid);
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await settle(tester);
    final last =
        verify(() => list(captureAny())).captured.last as ListActionLogParams;
    expect(
      last.filter,
      const ActionLogFilter(
        actorId: uuid,
        action: 'reports.case',
        module: 'reports',
        objectType: 'report_case',
        caseId: uuid,
      ),
    );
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

  testWidgets('the empty state', (tester) async {
    when(() => list(any())).thenAnswer((_) async => Right(pageOf([])));
    await pump(tester);
    expect(find.text('No entries yet'), findsOneWidget);
  });

  testWidgets('a 403 shows the not available state', (tester) async {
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
    expect(find.text('Aigerim Admin, Admin'), findsNothing);
  });

  testWidgets('no connection offers to try again', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 'test')),
    );
    await pump(tester);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.widgetWithText(KezinButton, 'Try again'), findsOneWidget);
  });

  testWidgets('pages through the log', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(pageOf([actionEntry()], totalPages: 3)),
    );
    await pump(tester);
    expect(find.byType(KezinDesktopPagination), findsOneWidget);
  });
}
