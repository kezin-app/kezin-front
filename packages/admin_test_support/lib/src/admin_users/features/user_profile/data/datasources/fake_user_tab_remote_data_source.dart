// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_profile_remote_data_source.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:admin_users/src/features/user_profile/data/datasources/user_tab_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';
import 'package:flutter/foundation.dart';

/// A seeded test double for the profile's lists, registered in every
/// environment because the blocks, reports, events and participations
/// backends do not serve them yet. User 1 has rows in every list (25 joined
/// events, two pages), user 2 has none, the others a few. A user outside
/// the seed (any real user) is `USER_NOT_FOUND`, so with the real backend
/// these tabs show their error state rather than invented rows.
class FakeUserTabRemoteDataSource implements UserTabRemoteDataSource {
  FakeUserTabRemoteDataSource()
    : this.withClock(DateTime.now, delay: const Duration(milliseconds: 300));

  @visibleForTesting
  FakeUserTabRemoteDataSource.withClock(
    this._now, {
    this.delay = Duration.zero,
  });

  final DateTime Function() _now;
  final Duration delay;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const loadOp = 'users.tab';

  @override
  Future<UserTabPage> loadTab({
    required String userId,
    required UserProfileTab tab,
    required int page,
    required int limit,
  }) async {
    await FakeCallControl.instance.enter(loadOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final number = FakeUserProfileRemoteDataSource.numberOf(userId);
    if (number == null) {
      throw fakeAdminApiError(
        path: '/v1/admin/users/$userId',
        statusCode: 404,
        errorCode: 'USER_NOT_FOUND',
      );
    }
    final now = _now().toUtc();
    final total = switch (number) {
      2 => 0,
      1 => tab == UserProfileTab.eventsJoined ? 25 : 3,
      _ => number % 3,
    };
    final first = (page - 1) * limit;
    final rows = [
      for (var i = first; i < total && i < first + limit; i++)
        UserTabRow(
          id: '${tab.name}-$i',
          title: switch (tab) {
            UserProfileTab.blocksBy ||
            UserProfileTab.blocksAgainst => 'Person ${i + 1}',
            UserProfileTab.reportsBy ||
            UserProfileTab.reportsAgainst => 'KZ-2026-${100000 + i}',
            UserProfileTab.moderationHistory => 'warn',
            _ => 'Meetup ${i + 1}',
          },
          subtitle: switch (tab) {
            UserProfileTab.reportsBy ||
            UserProfileTab.reportsAgainst => 'Event ${i + 1}',
            UserProfileTab.moderationHistory => 'Rule P${i + 1}',
            _ => null,
          },
          status: switch (tab) {
            UserProfileTab.reportsBy ||
            UserProfileTab.reportsAgainst => 'received',
            UserProfileTab.moderationHistory => 'active',
            UserProfileTab.eventsOrganized => 'published',
            UserProfileTab.eventsJoined => 'going',
            _ => null,
          },
          at: now.subtract(Duration(days: i + 1)),
        ),
    ];
    return UserTabPage(
      rows: rows,
      page: page,
      totalPages: total == 0 ? 1 : (total / limit).ceil(),
      totalItems: total,
    );
  }
}
