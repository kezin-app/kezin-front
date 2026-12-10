import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/features/user_search/data/datasources/fake_user_search_remote_data_source.dart';
import 'package:admin_users/src/features/user_search/data/models/user_search_remote_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/user_fixtures.dart';

void main() {
  final source = FakeUserSearchRemoteDataSource.withClock(() => fixtureNow);

  UserSearchRemoteRequest request({
    String? q,
    AdminUsersListUsersSearchBy by = AdminUsersListUsersSearchBy.auto,
    List<AccountStatus>? status,
    int page = 1,
    String sortKey = 'created_at',
  }) => UserSearchRemoteRequest(
    pageNumber: page,
    limit: 20,
    sortKey: sortKey,
    sortingMethod: AdminUsersListAccountDeletionsSortingMethod.desc,
    searchBy: by,
    q: q,
    status: status,
  );

  String? errorCodeOf(DioException error) {
    final data = error.response?.data;
    return data is Map
        ? ErrorResponse.fromJson(
            Map<String, Object?>.from(data),
          ).details.errorCode
        : null;
  }

  test('lists everyone newest first over two pages', () async {
    final first = await source.listUsers(request());
    final second = await source.listUsers(request(page: 2));

    expect(first.items, hasLength(20));
    expect(second.items, hasLength(6));
    expect(first.pagination.totalItems, 26);
    expect(first.pagination.totalPages, 2);
    expect(first.items.first.userId, FakeUserSeed.idOf(1));
  });

  test('answers the last four digits of a phone, never the number', () async {
    final page = await source.listUsers(request());

    for (final item in page.items) {
      expect(item.phoneLast4 ?? '0000', matches(RegExp(r'^\d{4}$')));
      expect(item.toJson().toString(), isNot(contains('+7701')));
    }
  });

  test('a phone matches exactly', () async {
    final page = await source.listUsers(
      request(
        q: FakeUserSeed.phoneOf(2),
        by: AdminUsersListUsersSearchBy.phone,
      ),
    );

    expect(page.items.map((e) => e.userId), [FakeUserSeed.idOf(2)]);
    expect(page.items.single.phoneLast4, '0002');
  });

  test('auto picks a phone by its plus sign and a name otherwise', () async {
    final byPhone = await source.listUsers(request(q: FakeUserSeed.phoneOf(3)));
    final byName = await source.listUsers(request(q: 'aigerim'));

    expect(byPhone.items.single.userId, FakeUserSeed.idOf(3));
    expect(byName.items.single.displayName, 'Aigerim S.');
  });

  test('an event ID returns the Organizer and the participants', () async {
    final page = await source.listUsers(request(q: FakeUserSeed.eventOne));

    expect(
      page.items.map((e) => e.userId).toSet(),
      {
        for (final n in [1, 2, 3]) FakeUserSeed.idOf(n),
      },
    );
  });

  test('a user ID matches one account', () async {
    final page = await source.listUsers(
      request(q: FakeUserSeed.idOf(9), by: AdminUsersListUsersSearchBy.userId),
    );

    expect(page.items.map((e) => e.userId), [FakeUserSeed.idOf(9)]);
  });

  test('the blocked filter lists suspended and banned accounts', () async {
    final page = await source.listUsers(
      request(status: [AccountStatus.suspended, AccountStatus.banned]),
    );

    expect(page.items, hasLength(4));
    expect(
      page.items.map((e) => e.status).toSet(),
      {AccountStatus.suspended, AccountStatus.banned},
    );
  });

  test('an erased account has no name and no phone', () async {
    final page = await source.listUsers(
      request(status: [AccountStatus.deleted]),
    );

    expect(page.items.single.displayName, isNull);
    expect(page.items.single.phoneLast4, isNull);
  });

  test('a text the server refuses is SEARCH_QUERY_INVALID (422)', () async {
    for (final bad in [
      request(q: '8701', by: AdminUsersListUsersSearchBy.phone),
      request(q: 'x', by: AdminUsersListUsersSearchBy.userId),
      request(q: 'a' * 101),
    ]) {
      await expectLater(
        source.listUsers(bad),
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', 422)
              .having(errorCodeOf, 'code', 'SEARCH_QUERY_INVALID'),
        ),
      );
    }
  });

  test('an unknown sort key is INVALID_SORT_KEY', () async {
    await expectLater(
      source.listUsers(request(sortKey: 'email')),
      throwsA(
        isA<DioException>().having(errorCodeOf, 'code', 'INVALID_SORT_KEY'),
      ),
    );
  });
}
