import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/common/domain/usecases/get_users_section_access_use_case.dart';
import 'package:admin_users/src/common/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_page.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_query.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:admin_users/src/features/user_search/domain/usecases/search_users_use_case.dart';
import 'package:admin_users/src/features/user_search/presentation/blocs/user_search/user_search_bloc.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/user_search_view.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/users_list_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/pump_users.dart';
import '../../../../helpers/user_fixtures.dart';
import '../../../../helpers/users_ui.dart';

class _MockUseCase extends Mock implements SearchUsersUseCase {}

class _MockAccessUseCase extends Mock implements GetUsersSectionAccessUseCase {}

void main() {
  late _MockUseCase useCase;
  late List<String> openedPaths;

  setUpAll(
    () => registerFallbackValue(
      const SearchUsersParams(query: UserSearchQuery.none),
    ),
  );

  setUp(() {
    useCase = _MockUseCase();
    openedPaths = [];
  });

  void answer(Either<Failure, UserSearchPage> result) =>
      when(() => useCase(any())).thenAnswer((_) async => result);

  Future<UserSearchBloc> pump(WidgetTester tester) async {
    final bloc = UserSearchBloc(useCase)..add(const UserSearchStartedEvent());
    addTearDown(bloc.close);
    await pumpUsers(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider(
            create: (_) => UsersSectionAccessBloc(_MockAccessUseCase()),
          ),
        ],
        child: const UserSearchView(),
      ),
      wrap: (app) => RepositoryProvider.value(
        value: AdminPathOpener(openedPaths.add),
        child: app,
      ),
    );
    return bloc;
  }

  const refusal = AdminApiFailure(
    source: 'test',
    statusCode: 422,
    errorCode: 'SEARCH_QUERY_INVALID',
    details: FailureDetails(statusCode: 422),
  );

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    answer(
      Right(
        searchPage([
          summary('1', name: 'Aigerim S.', last4: '0001'),
          summary(
            '2',
            name: 'Marat K.',
            last4: '0002',
            status: AdminUserStatus.banned,
          ),
        ]),
      ),
    );
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists name, masked phone and status; never a full phone', (
    tester,
  ) async {
    answer(
      Right(
        searchPage([
          summary('1', name: 'Aigerim S.', last4: '0001'),
          summary(
            '2',
            name: 'Nurlan T.',
            last4: '0002',
            status: AdminUserStatus.banned,
          ),
          summary('3', last4: null, status: AdminUserStatus.deletionRequested),
          summary('4', name: '', status: AdminUserStatus.deleted).copyErased(),
        ]),
      ),
    );
    await pump(tester);

    expect(find.text('Aigerim S.'), findsOneWidget);
    expect(find.text('•••• 0001'), findsOneWidget);
    expect(find.text('•••• 0002'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Banned'), findsOneWidget);
    expect(find.text('Deletion requested'), findsOneWidget);
    expect(find.text('No phone'), findsNWidgets(2));
    expect(find.text('Erased account'), findsOneWidget);
    expect(find.textContaining('+7'), findsNothing);
  });

  testWidgets('before the first request it shows loading rows, not empty', (
    tester,
  ) async {
    final bloc = UserSearchBloc(useCase);
    addTearDown(bloc.close);
    await pumpUsers(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider(
            create: (_) => UsersSectionAccessBloc(_MockAccessUseCase()),
          ),
        ],
        child: const UserSearchView(),
      ),
    );

    expect(find.text('No users found'), findsNothing);
    expect(tableSkeletonRows, findsWidgets);
  });

  testWidgets('shows the empty state', (tester) async {
    answer(Right(searchPage(const [])));
    await pump(tester);

    expect(find.text('No users found'), findsOneWidget);
    expect(find.text('There are no accounts yet.'), findsOneWidget);
  });

  testWidgets('an empty search result says nothing matched', (tester) async {
    answer(Right(searchPage([summary('1')])));
    final bloc = await pump(tester);
    answer(Right(searchPage(const [])));

    bloc.add(const UserSearchSubmittedEvent('nobody'));
    await settle(tester);

    expect(find.text('No users found'), findsOneWidget);
    expect(find.textContaining('Nothing matches this search'), findsOneWidget);
  });

  testWidgets('the error state has a retry that reloads', (tester) async {
    answer(const Left(RequestFailedFailure(source: 'test')));
    await pump(tester);
    expect(find.text('The users could not be loaded'), findsOneWidget);

    answer(Right(searchPage([summary('1', name: 'Aigerim S.')])));
    await tester.tap(find.text('Try again'));
    await settle(tester);

    expect(find.text('Aigerim S.'), findsOneWidget);
    expect(find.text('The users could not be loaded'), findsNothing);
  });

  testWidgets('no network has its own state with a retry', (tester) async {
    answer(const Left(NoConnectionFailure(source: 'test')));
    await pump(tester);

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('SEARCH_QUERY_INVALID shows its message', (tester) async {
    answer(const Left(refusal));
    await pump(tester);

    expect(find.text('This search cannot be run'), findsOneWidget);
    expect(
      find.textContaining('a phone is written with the country code'),
      findsOneWidget,
    );
  });

  testWidgets('a 403 is the normal "not available" state, not a crash', (
    tester,
  ) async {
    answer(
      const Left(
        RequestFailedFailure(
          source: 'test',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    await pump(tester);

    expect(find.byType(AdminNotAvailableState), findsOneWidget);
    expect(find.byType(UsersListView), findsNothing);
  });

  testWidgets('Refresh reloads the current page', (tester) async {
    answer(Right(searchPage([summary('1')])));
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Refresh'));
    await settle(tester);

    verify(
      () => useCase(const SearchUsersParams(query: UserSearchQuery.none)),
    ).called(2);
  });

  testWidgets('a failed reload with rows shown is an error snackbar', (
    tester,
  ) async {
    answer(Right(searchPage([summary('1', name: 'Aigerim S.')])));
    await pump(tester);

    answer(const Left(NoConnectionFailure(source: 'test')));
    await tester.tap(find.widgetWithText(KezinButton, 'Refresh'));
    await settle(tester);

    expect(find.text('Aigerim S.'), findsOneWidget);
    expect(find.text('The users could not be loaded'), findsNothing);
    expect(find.text('No internet connection'), findsOneWidget);
  });

  testWidgets('a row opens the profile path', (
    tester,
  ) async {
    answer(Right(searchPage([summary('1', name: 'Aigerim S.')])));
    await pump(tester);

    await tester.tap(find.text('Aigerim S.'));
    await tester.pump();

    expect(openedPaths, [AdminUsersPaths.profileOf('user-1')]);
  });

  testWidgets('typing a phone and pressing Search sends it with its type', (
    tester,
  ) async {
    answer(Right(searchPage([summary('1')])));
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinChoiceChip, 'Phone'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText), '+77010000001');
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Search'));
    await settle(tester);

    verify(
      () => useCase(
        const SearchUsersParams(
          query: UserSearchQuery(
            text: '+77010000001',
            searchBy: UserSearchBy.phone,
          ),
        ),
      ),
    ).called(1);
  });

  testWidgets('the search type chips are one choice, Automatic first', (
    tester,
  ) async {
    answer(Right(searchPage([summary('1')])));
    await pump(tester);

    final chips = tester
        .widgetList<KezinChoiceChip>(find.byType(KezinChoiceChip))
        .toList();
    expect(chips.map((c) => c.label), [
      'Automatic',
      'Phone',
      'Display name',
      'User ID',
      'Event ID',
    ]);
    expect(chips.where((c) => c.selected).single.label, 'Automatic');
  });

  testWidgets('the filter panel has the status group and applies Blocked', (
    tester,
  ) async {
    answer(Right(searchPage([summary('1')])));
    await pump(tester);

    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await settle(tester);
    expect(find.byType(KezinDesktopFilterPanel), findsOneWidget);
    expect(find.byType(KezinAdminUserFilterContent), findsOneWidget);
    expect(find.text('User status'), findsOneWidget);
    expect(find.text('All statuses'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);

    await tester.tap(find.text('Blocked'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await settle(tester);

    verify(
      () => useCase(
        const SearchUsersParams(
          query: UserSearchQuery(status: UserStatusFilter.blocked),
        ),
      ),
    ).called(1);
    expect(find.widgetWithText(KezinButton, 'Filters (1)'), findsOneWidget);
  });

  testWidgets('Reset in the filter panel goes back to all statuses', (
    tester,
  ) async {
    answer(Right(searchPage([summary('1')])));
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Filters'));
    await settle(tester);

    expect(
      tester
          .widget<KezinButton>(find.widgetWithText(KezinButton, 'Reset'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Blocked'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Reset'));
    await tester.pump();
    await tester.tap(find.widgetWithText(KezinButton, 'Apply'));
    await settle(tester);

    verify(
      () => useCase(const SearchUsersParams(query: UserSearchQuery.none)),
    ).called(2);
  });

  testWidgets('pagination asks for the next page', (tester) async {
    answer(Right(searchPage([summary('1')], totalPages: 2, totalItems: 21)));
    await pump(tester);
    expect(find.text('Page 1 of 2'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel(RegExp('Next', caseSensitive: false)).first,
    );
    await settle(tester);

    verify(
      () => useCase(
        const SearchUsersParams(query: UserSearchQuery.none, page: 2),
      ),
    ).called(1);
  });

  testWidgets('the table and its rows have semantics', (tester) async {
    final handle = tester.ensureSemantics();
    answer(Right(searchPage([summary('1', name: 'Aigerim S.')])));
    await pump(tester);

    expect(find.bySemanticsLabel(RegExp('Display name')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Search')), findsWidgets);
    handle.dispose();
  });
}
