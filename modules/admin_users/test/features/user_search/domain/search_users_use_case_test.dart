import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_query.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_status_filter.dart';
import 'package:admin_users/src/features/user_search/domain/repositories/user_search_repository.dart';
import 'package:admin_users/src/features/user_search/domain/usecases/search_users_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/user_fixtures.dart';

class _MockRepository extends Mock implements UserSearchRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

String? codeOf(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;
  late SearchUsersUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    useCase = SearchUsersUseCase(repository, session);
    registerFallbackValue(UserSearchBy.auto);
    when(() => session.currentStaff).thenReturn(
      const AdminCurrentStaff(
        userId: 'staff-1',
        email: 's@example.test',
        displayName: 'S',
        role: AdminStaffRole.support,
      ),
    );
    when(
      () => repository.search(
        page: any(named: 'page'),
        text: any(named: 'text'),
        searchBy: any(named: 'searchBy'),
        statuses: any(named: 'statuses'),
      ),
    ).thenAnswer((_) async => Right(searchPage([summary('1')])));
  });

  Future<Either<Failure, Object?>> run(
    UserSearchQuery query, {
    int page = 1,
  }) => useCase(SearchUsersParams(query: query, page: page));

  void verifySent({
    String? text,
    UserSearchBy searchBy = UserSearchBy.auto,
    List<AdminUserStatus> statuses = const [],
    int page = 1,
  }) => verify(
    () => repository.search(
      page: page,
      text: text,
      searchBy: searchBy,
      statuses: statuses,
    ),
  ).called(1);

  void verifyNothingSent() => verifyNever(
    () => repository.search(
      page: any(named: 'page'),
      text: any(named: 'text'),
      searchBy: any(named: 'searchBy'),
      statuses: any(named: 'statuses'),
    ),
  );

  test('every staff role may search (Support included)', () async {
    for (final role in AdminStaffRole.values) {
      when(() => session.currentStaff).thenReturn(
        AdminCurrentStaff(
          userId: 'staff-1',
          email: 's@example.test',
          displayName: 'S',
          role: role,
        ),
      );
      expect(
        (await run(UserSearchQuery.none)).isRight(),
        isTrue,
        reason: '$role',
      );
    }
  });

  test('nobody signed in is unauthorized without a request', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await run(const UserSearchQuery(text: 'Aigerim'));

    expect(result.fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
    verifyNothingSent();
  });

  test('an empty text lists everyone and sends no text', () async {
    await run(const UserSearchQuery(text: '   '));

    verifySent();
  });

  test('the blocked status sends suspended and banned', () async {
    await run(const UserSearchQuery(status: UserStatusFilter.blocked));

    verifySent(
      statuses: [AdminUserStatus.suspended, AdminUserStatus.banned],
    );
  });

  test('a display name is sent trimmed with its search type', () async {
    await run(
      const UserSearchQuery(
        text: '  Aigerim ',
        searchBy: UserSearchBy.displayName,
      ),
    );

    verifySent(text: 'Aigerim', searchBy: UserSearchBy.displayName);
  });

  test('a phone drops spaces, dashes and brackets', () async {
    await run(
      const UserSearchQuery(
        text: '+7 (701) 000-00-01',
        searchBy: UserSearchBy.phone,
      ),
    );

    verifySent(text: '+77010000001', searchBy: UserSearchBy.phone);
  });

  test('an automatic search of a phone shape sends the E.164 number', () async {
    await run(const UserSearchQuery(text: '+7 701 000 00 01'));

    verifySent(text: '+77010000001');
  });

  test('an automatic search of a name is sent as typed', () async {
    await run(const UserSearchQuery(text: 'Nurlan 7'));

    verifySent(text: 'Nurlan 7');
  });

  test('a phone without a country code is refused without a request', () async {
    final result = await run(
      const UserSearchQuery(text: '7010000001', searchBy: UserSearchBy.phone),
    );

    expect(codeOf(result), 'SEARCH_QUERY_INVALID');
    expect(result.fold((f) => f.details?.statusCode, (_) => null), 422);
    verifyNothingSent();
  });

  test('a local 8 number is sent as +7, by phone and automatically', () async {
    await run(
      const UserSearchQuery(
        text: '8 (700) 555-00-01',
        searchBy: UserSearchBy.phone,
      ),
    );
    verifySent(text: '+77005550001', searchBy: UserSearchBy.phone);

    await run(const UserSearchQuery(text: '8 (700) 555-00-01'));
    verifySent(text: '+77005550001');
  });

  test('a user or event ID must be a UUID', () async {
    for (final by in [UserSearchBy.userId, UserSearchBy.eventId]) {
      final bad = await run(UserSearchQuery(text: 'not-an-id', searchBy: by));
      expect(codeOf(bad), 'SEARCH_QUERY_INVALID');
    }
    verifyNothingSent();

    await run(
      const UserSearchQuery(
        text: '11111111-1111-4111-8111-111111111111',
        searchBy: UserSearchBy.eventId,
      ),
    );
    verifySent(
      text: '11111111-1111-4111-8111-111111111111',
      searchBy: UserSearchBy.eventId,
    );
  });

  test('a text over 100 characters is refused without a request', () async {
    final result = await run(UserSearchQuery(text: 'a' * 101));

    expect(codeOf(result), 'SEARCH_QUERY_INVALID');
    verifyNothingSent();
  });

  test(
    'a page below 1 is sent as 1; a repository failure comes back',
    () async {
      when(
        () => repository.search(
          page: any(named: 'page'),
          text: any(named: 'text'),
          searchBy: any(named: 'searchBy'),
          statuses: any(named: 'statuses'),
        ),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      final result = await run(UserSearchQuery.none, page: 0);

      expect(result.fold((f) => f, (_) => null), isA<NoConnectionFailure>());
      verifySent();
    },
  );
}
