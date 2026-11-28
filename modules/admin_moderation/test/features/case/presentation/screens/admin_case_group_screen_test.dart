import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_list_item.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_person.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_cases_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_list/case_list_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_group_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../helpers/case_fixtures.dart';
import '../../../../helpers/queue_fixtures.dart';

class _MockList extends Mock implements ListCasesUseCase {}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _MockList listCases;
  late AdminRouteRegistry registry;
  const query = CaseListQuery.group('group-1');

  setUpAll(() => registerFallbackValue(const ListCasesParams(query: query)));

  setUp(() {
    listCases = _MockList();
    registry = AdminRouteRegistry();
  });

  void answer(Either<Failure, CaseListPage> result) =>
      when(() => listCases(any())).thenAnswer((_) async => result);

  Future<void> pump(WidgetTester tester, {String title = 'Case group'}) async {
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = CaseListBloc(listCases, now: () => fixtureNow)
      ..add(const CaseListStartedEvent(query));
    addTearDown(bloc.close);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: registry,
        child: MaterialApp(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AdminModerationLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: AdminModerationLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider.value(
              value: bloc,
              child: CaseGroupView(title: title),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
  }

  testWidgets('lists the member cases with reporter, number and own deadline', (
    tester,
  ) async {
    answer(
      Right(
        caseListPage([
          caseListItem('1', groupId: 'group-1', dueIn: const Duration(days: 2)),
          caseListItem(
            '2',
            groupId: 'group-1',
            reporter: const CasePerson(
              userId: 'u-2',
              displayName: 'Dias',
              isDeleted: false,
            ),
            dueIn: const Duration(days: 9),
          ),
        ]),
      ),
    );
    await pump(tester);

    expect(find.text('C-1'), findsOneWidget);
    expect(find.text('C-2'), findsOneWidget);
    expect(find.text('Aigerim'), findsOneWidget);
    expect(find.text('Dias'), findsOneWidget);
    expect(find.text('in 2 days'), findsOneWidget);
    expect(find.text('in 9 days'), findsOneWidget);
    expect(
      find.text('Every reporter of this group gets a reply.'),
      findsOneWidget,
    );
    expect(find.text('Case group'), findsOneWidget);
    verify(() => listCases(const ListCasesParams(query: query))).called(1);
  });

  testWidgets('an invitation file has its own title', (tester) async {
    answer(Right(caseListPage([caseListItem('1')])));
    await pump(tester, title: 'Invitation file');

    expect(find.text('Invitation file'), findsOneWidget);
  });

  testWidgets('a row opens its case, with the mouse and the keyboard', (
    tester,
  ) async {
    final opened = <AdminRouteContract>[];
    registry.register<AdminCaseRouteContract>(opened.add);
    answer(Right(caseListPage([caseListItem('1'), caseListItem('2')])));
    await pump(tester);

    await tester.tap(find.text('C-2'));
    expect(opened.last, const AdminCaseRouteContract(caseId: 'case-2'));

    Focus.of(tester.element(find.text('Aigerim').first)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened.length, 2);
  });

  testWidgets('an empty group says so', (tester) async {
    answer(Right(caseListPage(const [])));
    await pump(tester);

    expect(find.text('No cases in this group'), findsOneWidget);
  });

  testWidgets('a 403 is the normal "not available" state', (tester) async {
    answer(
      const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    await pump(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });

  testWidgets('no network has a retry that reloads', (tester) async {
    answer(const Left(NoConnectionFailure(source: 'test')));
    await pump(tester);
    expect(find.text('No connection'), findsOneWidget);

    answer(Right(caseListPage([caseListItem('1')])));
    await tester.tap(find.text('Retry'));
    await _settle(tester);

    expect(find.text('C-1'), findsOneWidget);
  });

  testWidgets('pagination asks for the next page', (tester) async {
    answer(
      Right(
        caseListPage(
          [caseListItem('1')],
          totalPages: 2,
          totalItems: 21,
        ),
      ),
    );
    await pump(tester);
    expect(find.text('Page 1 of 2'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel(RegExp('Next', caseSensitive: false)).first,
    );
    await _settle(tester);

    verify(
      () => listCases(const ListCasesParams(query: query, page: 2)),
    ).called(1);
  });

  testWidgets('the table is named for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    answer(Right(caseListPage([caseListItem('1')])));
    await pump(tester);

    expect(find.bySemanticsLabel('Cases of the group'), findsOneWidget);
    handle.dispose();
  });
}
