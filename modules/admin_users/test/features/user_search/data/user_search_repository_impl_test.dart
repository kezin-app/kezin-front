import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_users/src/features/user_search/data/datasources/user_search_remote_data_source.dart';
import 'package:admin_users/src/features/user_search/data/models/user_search_remote_request.dart';
import 'package:admin_users/src/features/user_search/data/repositories/user_search_repository_impl.dart';
import 'package:admin_users/src/features/user_search/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:core/core.dart' hide PaginationMeta;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements UserSearchRemoteDataSource {}

void main() {
  late _MockSource source;
  late UserSearchRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const UserSearchRemoteRequest(
        pageNumber: 1,
        limit: 20,
        sortKey: 'created_at',
        sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
        searchBy: AdminUsersListUsersSearchBy.auto,
      ),
    );
  });

  setUp(() {
    source = _MockSource();
    repository = UserSearchRepositoryImpl(source);
  });

  AdminUserListItem dto(AccountStatus status, {String? last4 = '4321'}) =>
      AdminUserListItem(
        userId: '00000000-0000-4000-8000-000000000001',
        displayName: 'Aigerim S.',
        avatar: null,
        phoneLast4: last4,
        status: status,
        role: AdminUserRole.user,
        createdAt: DateTime.utc(2026, 11),
      );

  AdminUserPageResponse response(List<AdminUserListItem> items) =>
      AdminUserPageResponse(
        items: items,
        pagination: const PaginationMeta(
          page: 2,
          limit: 20,
          totalItems: 21,
          totalPages: 2,
          hasNext: false,
          hasPrevious: true,
        ),
      );

  test('sends the query newest first and maps the page', () async {
    when(
      () => source.listUsers(any()),
    ).thenAnswer((_) async => response([dto(AccountStatus.banned)]));

    final result = await repository.search(
      page: 2,
      text: '+77010000001',
      searchBy: UserSearchBy.phone,
      statuses: const [AdminUserStatus.suspended, AdminUserStatus.banned],
    );

    final sent =
        verify(() => source.listUsers(captureAny())).captured.single
            as UserSearchRemoteRequest;
    expect(sent.pageNumber, 2);
    expect(sent.limit, UserSearchRepositoryImpl.pageSize);
    expect(sent.sortKey, 'created_at');
    expect(
      sent.sortingMethod,
      AdminUsersListAccountDeletionsSortingMethod.desc,
    );
    expect(sent.q, '+77010000001');
    expect(sent.searchBy, AdminUsersListUsersSearchBy.phone);
    expect(sent.status, [AccountStatus.suspended, AccountStatus.banned]);
    final page = result.getOrElse(() => throw StateError('no page'));
    expect(page.page, 2);
    expect(page.totalPages, 2);
    expect(page.totalItems, 21);
    expect(page.items.single.displayName, 'Aigerim S.');
    expect(page.items.single.phoneLast4, '4321');
    expect(page.items.single.status, AdminUserStatus.banned);
  });

  test('sends no status when none is chosen', () async {
    when(() => source.listUsers(any())).thenAnswer((_) async => response([]));

    await repository.search(page: 1);

    final sent =
        verify(() => source.listUsers(captureAny())).captured.single
            as UserSearchRemoteRequest;
    expect(sent.status, isNull);
    expect(sent.q, isNull);
  });

  test('a 403 is a forbidden failure', () async {
    when(() => source.listUsers(any())).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/users',
        method: 'GET',
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      ),
    );

    final result = await repository.search(page: 1);

    final failure = result.fold((f) => f, (_) => null);
    expect(failure?.details?.statusCode, 403);
  });

  test('a lost connection and a malformed answer are failures', () async {
    when(() => source.listUsers(any())).thenThrow(
      DioException.connectionError(
        requestOptions: RequestOptions(path: '/v1/admin/users'),
        reason: 'offline',
      ),
    );
    expect(
      (await repository.search(page: 1)).fold((f) => f, (_) => null),
      isA<NoConnectionFailure>(),
    );

    when(() => source.listUsers(any())).thenThrow(const FormatException('x'));
    expect(
      (await repository.search(page: 1)).fold((f) => f, (_) => null),
      isA<InvalidResponseFailure>(),
    );
  });
}
