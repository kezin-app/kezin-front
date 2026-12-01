import 'dart:async';

import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_page.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_query.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:admin_users/src/features/user_search/domain/usecases/search_users_use_case.dart';
import 'package:admin_users/src/features/user_search/presentation/blocs/user_search/user_search_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/user_fixtures.dart';

class _MockUseCase extends Mock implements SearchUsersUseCase {}

void main() {
  late _MockUseCase useCase;
  final first = searchPage([summary('1')], totalPages: 2, totalItems: 21);

  setUpAll(
    () => registerFallbackValue(
      const SearchUsersParams(query: UserSearchQuery.none),
    ),
  );

  setUp(() {
    useCase = _MockUseCase();
    when(() => useCase(any())).thenAnswer((_) async => Right(first));
  });

  UserSearchBloc build() => UserSearchBloc(useCase);

  blocTest<UserSearchBloc, UserSearchState>(
    'started lists everyone from page 1',
    build: build,
    act: (bloc) => bloc.add(const UserSearchStartedEvent()),
    expect: () => [
      isA<UserSearchState>().having((s) => s.status.isLoading, 'loading', true),
      isA<UserSearchState>()
          .having((s) => s.status.isSuccess, 'success', true)
          .having((s) => s.users, 'users', first.items)
          .having((s) => s.totalPages, 'pages', 2)
          .having((s) => s.totalItems, 'total', 21),
    ],
    verify: (_) => verify(
      () => useCase(const SearchUsersParams(query: UserSearchQuery.none)),
    ).called(1),
  );

  blocTest<UserSearchBloc, UserSearchState>(
    'a search trims the text, goes to page 1 and clears the old rows',
    build: build,
    seed: () => UserSearchState(
      users: first.items,
      page: 2,
      totalPages: 2,
      status: const StateStatus.success(),
    ),
    act: (bloc) => bloc.add(const UserSearchSubmittedEvent('  Aigerim ')),
    expect: () => [
      isA<UserSearchState>()
          .having((s) => s.status.isLoading, 'loading', true)
          .having((s) => s.users, 'users', isEmpty)
          .having((s) => s.page, 'page', 1)
          .having((s) => s.query.text, 'text', 'Aigerim'),
      isA<UserSearchState>().having((s) => s.users, 'users', first.items),
    ],
    verify: (_) => verify(
      () => useCase(
        const SearchUsersParams(query: UserSearchQuery(text: 'Aigerim')),
      ),
    ).called(1),
  );

  blocTest<UserSearchBloc, UserSearchState>(
    'an empty search resets the text',
    build: build,
    seed: () => const UserSearchState(query: UserSearchQuery(text: 'Aigerim')),
    act: (bloc) => bloc.add(const UserSearchSubmittedEvent('')),
    verify: (bloc) {
      expect(bloc.state.query.text, '');
      verify(
        () => useCase(const SearchUsersParams(query: UserSearchQuery.none)),
      ).called(1);
    },
  );

  blocTest<UserSearchBloc, UserSearchState>(
    'a new search type without a text only changes the query',
    build: build,
    act: (bloc) =>
        bloc.add(const UserSearchByChangedEvent(UserSearchBy.eventId)),
    expect: () => [
      isA<UserSearchState>().having(
        (s) => s.query.searchBy,
        'by',
        UserSearchBy.eventId,
      ),
    ],
    verify: (_) => verifyNever(() => useCase(any())),
  );

  blocTest<UserSearchBloc, UserSearchState>(
    'a new search type with a text searches again',
    build: build,
    seed: () => const UserSearchState(query: UserSearchQuery(text: '+7701')),
    act: (bloc) => bloc.add(const UserSearchByChangedEvent(UserSearchBy.phone)),
    verify: (_) => verify(
      () => useCase(
        const SearchUsersParams(
          query: UserSearchQuery(text: '+7701', searchBy: UserSearchBy.phone),
        ),
      ),
    ).called(1),
  );

  blocTest<UserSearchBloc, UserSearchState>(
    'a status filter goes back to page 1',
    build: build,
    seed: () => UserSearchState(users: first.items, page: 2, totalPages: 2),
    act: (bloc) =>
        bloc.add(const UserSearchStatusChangedEvent(UserStatusFilter.blocked)),
    verify: (_) => verify(
      () => useCase(
        const SearchUsersParams(
          query: UserSearchQuery(status: UserStatusFilter.blocked),
        ),
      ),
    ).called(1),
  );

  blocTest<UserSearchBloc, UserSearchState>(
    'a page change keeps the rows while it loads',
    build: build,
    seed: () => UserSearchState(users: first.items, totalPages: 2),
    act: (bloc) => bloc.add(const UserSearchPageChangedEvent(2)),
    expect: () => [
      isA<UserSearchState>()
          .having((s) => s.status.isLoading, 'loading', true)
          .having((s) => s.users, 'users', first.items)
          .having((s) => s.page, 'page', 2),
      isA<UserSearchState>().having((s) => s.status.isSuccess, 'ok', true),
    ],
    verify: (_) => verify(
      () => useCase(
        const SearchUsersParams(query: UserSearchQuery.none, page: 2),
      ),
    ).called(1),
  );

  blocTest<UserSearchBloc, UserSearchState>(
    'a failed page change keeps the rows and the previous page',
    build: build,
    seed: () => UserSearchState(users: first.items, totalPages: 2),
    setUp: () => when(
      () => useCase(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't'))),
    act: (bloc) => bloc.add(const UserSearchPageChangedEvent(2)),
    verify: (bloc) {
      expect(bloc.state.failure, isA<NoConnectionFailure>());
      expect(bloc.state.users, first.items);
      expect(bloc.state.page, 1);
    },
  );

  test('the answer of an older request is dropped', () async {
    final slow = Completer<Either<Failure, UserSearchPage>>();
    when(
      () => useCase(
        const SearchUsersParams(query: UserSearchQuery(text: 'old')),
      ),
    ).thenAnswer((_) => slow.future);
    final newer = searchPage([summary('2')]);
    when(
      () => useCase(
        const SearchUsersParams(query: UserSearchQuery(text: 'new')),
      ),
    ).thenAnswer((_) async => Right(newer));
    final bloc = build()
      ..add(const UserSearchSubmittedEvent('old'))
      ..add(const UserSearchSubmittedEvent('new'));
    await bloc.stream.firstWhere((s) => s.users == newer.items);

    slow.complete(Right(first));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.users, newer.items);
    await bloc.close();
  });
}
