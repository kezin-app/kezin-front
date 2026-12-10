// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/user_search/data/datasources/user_search_remote_data_source.dart';
import 'package:admin_users/src/features/user_search/data/models/user_search_remote_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for `admin_users_list_users`
/// (tests only). It plays the
/// server: it matches the text by `search_by` (`phone` exactly as E.164,
/// `display_name` by a case-insensitive part, `user_id` exactly, `event_id` as
/// the event's Organizer and participants, `auto` by the shape of the text),
/// filters by `status`, sorts (`created_at`, `display_name`, `status`; any
/// other key is `INVALID_SORT_KEY`) and pages the seed. A text the server would
/// refuse is `SEARCH_QUERY_INVALID`. The answer holds the last four digits of a
/// phone, never the full number (BRQ-13 S3 step 1, R7). Every staff role is let
/// in.
class FakeUserSearchRemoteDataSource implements UserSearchRemoteDataSource {
  FakeUserSearchRemoteDataSource()
    : this.withClock(
        DateTime.now,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeUserSearchRemoteDataSource.withClock(
    this._now, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final Duration delay;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const searchOp = 'users.search';

  static const _path = '/v1/admin/users';
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );
  static final _e164 = RegExp(r'^\+[1-9]\d{7,14}$');

  @override
  Future<AdminUserPageResponse> listUsers(
    UserSearchRemoteRequest request,
  ) async {
    await FakeCallControl.instance.enter(searchOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    const keys = {'created_at', 'display_name', 'status'};
    if (!keys.contains(request.sortKey)) {
      throw _error('INVALID_SORT_KEY');
    }
    final text = request.q?.trim();
    if (text != null && (text.isEmpty || text.length > 100)) {
      throw _error('SEARCH_QUERY_INVALID');
    }
    final by = _resolve(request.searchBy, text);
    if (text != null &&
        ((by == AdminUsersListUsersSearchBy.phone && !_e164.hasMatch(text)) ||
            ((by == AdminUsersListUsersSearchBy.userId ||
                    by == AdminUsersListUsersSearchBy.eventId) &&
                !_uuid.hasMatch(text)))) {
      throw _error('SEARCH_QUERY_INVALID');
    }
    final statuses = request.status;
    final items = [
      for (final user in FakeUserSeed.seed(_now()))
        if (_matches(user, text, by) &&
            (statuses == null || statuses.contains(user.status)))
          user,
    ]..sort((a, b) => _compare(a, b, request));

    final limit = request.limit < 1 ? 20 : request.limit;
    final totalPages = items.isEmpty ? 1 : (items.length / limit).ceil();
    final page = request.pageNumber.clamp(1, totalPages);
    final start = (page - 1) * limit;
    final end = (start + limit).clamp(0, items.length);
    return AdminUserPageResponse(
      items: [for (final user in items.sublist(start, end)) user.toListItem()],
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: items.length,
        totalPages: totalPages,
        hasNext: page < totalPages,
        hasPrevious: page > 1,
      ),
    );
  }

  static AdminUsersListUsersSearchBy _resolve(
    AdminUsersListUsersSearchBy by,
    String? text,
  ) {
    if (by != AdminUsersListUsersSearchBy.auto || text == null) return by;
    if (text.startsWith('+')) return AdminUsersListUsersSearchBy.phone;
    if (_uuid.hasMatch(text)) {
      return FakeUserSeed.eventMembers.containsKey(text.toLowerCase())
          ? AdminUsersListUsersSearchBy.eventId
          : AdminUsersListUsersSearchBy.userId;
    }
    return AdminUsersListUsersSearchBy.displayName;
  }

  static bool _matches(
    FakeUserRecord user,
    String? text,
    AdminUsersListUsersSearchBy by,
  ) {
    if (text == null) return true;
    return switch (by) {
      AdminUsersListUsersSearchBy.phone => user.phone == text,
      AdminUsersListUsersSearchBy.displayName =>
        user.displayName?.toLowerCase().contains(text.toLowerCase()) ?? false,
      AdminUsersListUsersSearchBy.userId => user.userId == text.toLowerCase(),
      AdminUsersListUsersSearchBy.eventId => [
        for (final number
            in FakeUserSeed.eventMembers[text.toLowerCase()] ?? const <int>[])
          FakeUserSeed.idOf(number),
      ].contains(user.userId),
      AdminUsersListUsersSearchBy.auto => false,
    };
  }

  static int _compare(
    FakeUserRecord a,
    FakeUserRecord b,
    UserSearchRemoteRequest r,
  ) {
    final result = switch (r.sortKey) {
      'display_name' => (a.displayName ?? '').compareTo(b.displayName ?? ''),
      'status' => a.status.index.compareTo(b.status.index),
      _ => a.createdAt.compareTo(b.createdAt),
    };
    final ordered =
        r.sortingMethod == AdminUsersListAccountDeletionsSortingMethod.desc
        ? -result
        : result;
    return ordered != 0 ? ordered : a.userId.compareTo(b.userId);
  }

  static DioException _error(String code) => fakeAdminApiError(
    path: _path,
    statusCode: 422,
    errorCode: code,
  );
}
