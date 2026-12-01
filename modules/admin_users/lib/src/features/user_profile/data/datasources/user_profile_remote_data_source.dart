import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';

/// `admin_users_get_user` and the list operations of the profile's tabs
/// (`admin_blocks_list_blocks`, `admin_reports_list_cases`,
/// `admin_reports_list_actions`, `admin_events_list_events`,
/// `admin_participations_list_participations`). Throws what the generated
/// client throws (a `DioException`).
abstract class UserProfileRemoteDataSource {
  Future<AdminUserProfileResponse> getUser({
    required String userId,
    required AdminUserAccessReason accessReason,
    String? caseId,
  });

  Future<UserTabPage> loadTab({
    required String userId,
    required UserProfileTab tab,
    required int page,
    required int limit,
  });
}

/// The data source on the generated `/v1/admin` client. Not registered
/// yet: the users, blocks, reports, events and participations backends do
/// not exist, so `FakeUserProfileRemoteDataSource` serves
/// [UserProfileRemoteDataSource]. When the backends exist, register this
/// one (`@Singleton(as: UserProfileRemoteDataSource)`) and drop the fake.
class UserProfileRemoteDataSourceImpl implements UserProfileRemoteDataSource {
  UserProfileRemoteDataSourceImpl(this._api);

  final AdminApi _api;

  static const _sortKey = 'created_at';
  static const _desc = AdminUsersListAccountDeletionsSortingMethod.desc;

  @override
  Future<AdminUserProfileResponse> getUser({
    required String userId,
    required AdminUserAccessReason accessReason,
    String? caseId,
  }) => _api.adminUsers.adminUsersGetUser(
    userId: userId,
    accessReason: accessReason,
    caseId: caseId,
  );

  @override
  Future<UserTabPage> loadTab({
    required String userId,
    required UserProfileTab tab,
    required int page,
    required int limit,
  }) async {
    switch (tab) {
      case UserProfileTab.blocksBy:
      case UserProfileTab.blocksAgainst:
        final by = tab == UserProfileTab.blocksBy;
        final response = await _api.adminBlocks.adminBlocksListBlocks(
          userId: userId,
          direction: by
              ? AdminBlocksListBlocksDirection.by
              : AdminBlocksListBlocksDirection.against,
          pageNumber: page,
          limit: limit,
          sortKey: _sortKey,
          sortingMethod: _desc,
        );
        return _page(
          [
            for (final item in response.items)
              UserTabRow(
                id: '${item.blocker.userId}:${item.blocked.userId}',
                title: (by ? item.blocked : item.blocker).displayName,
                at: item.createdAt,
              ),
          ],
          response.pagination,
        );
      case UserProfileTab.reportsBy:
      case UserProfileTab.reportsAgainst:
        final by = tab == UserProfileTab.reportsBy;
        final response = await _api.adminReports.adminReportsListCases(
          reporterUserId: by ? userId : null,
          targetOwnerUserId: by ? null : userId,
          pageNumber: page,
          limit: limit,
          sortKey: _sortKey,
          sortingMethod: _desc,
        );
        return _page(
          [
            for (final item in response.items)
              UserTabRow(
                id: item.caseId,
                title: item.caseNumber,
                subtitle: item.targetTitle,
                status: item.status.value,
                at: item.createdAt,
              ),
          ],
          response.pagination,
        );
      case UserProfileTab.moderationHistory:
        final response = await _api.adminReports.adminReportsListActions(
          subjectUserId: userId,
          pageNumber: page,
          limit: limit,
          sortKey: _sortKey,
          sortingMethod: _desc,
        );
        return _page(
          [
            for (final item in response.items)
              UserTabRow(
                id: item.moderationActionId,
                title: item.actionType.value,
                subtitle: item.reason,
                status: item.status.value,
                at: item.createdAt,
              ),
          ],
          response.pagination,
        );
      case UserProfileTab.eventsOrganized:
        final response = await _api.adminEvents.adminEventsListEvents(
          organizerId: userId,
          pageNumber: page,
          limit: limit,
          sortKey: 'start_at',
          sortingMethod: _desc,
        );
        return _page(
          [
            for (final item in response.items)
              UserTabRow(
                id: item.eventId,
                title: item.title,
                status: item.state.value,
                at: item.startAt,
              ),
          ],
          response.pagination,
        );
      case UserProfileTab.eventsJoined:
        final response = await _api.adminParticipations
            .adminParticipationsListParticipations(
              userId: userId,
              pageNumber: page,
              limit: limit,
              sortKey: _sortKey,
              sortingMethod: _desc,
            );
        return _page(
          [
            for (final item in response.items)
              UserTabRow(
                id: item.id,
                title: item.event.title,
                status: item.status.value,
                at: item.event.startAt,
              ),
          ],
          response.pagination,
        );
    }
  }

  static UserTabPage _page(List<UserTabRow> rows, PaginationMeta meta) =>
      UserTabPage(
        rows: rows,
        page: meta.page,
        totalPages: meta.totalPages,
        totalItems: meta.totalItems,
      );
}
