import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_users/common/data/fakes/fake_user_seed.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_profile_remote_data_source.dart';
import 'package:admin_test_support/src/admin_users/features/user_profile/data/datasources/fake_user_tab_remote_data_source.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

String? _code(Object? error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  return data is Map<String, Object?>
      ? ErrorResponse.fromJson(data).details.errorCode
      : null;
}

void main() {
  late _MockSession session;
  late FakeUserProfileRemoteDataSource source;
  final id1 = FakeUserSeed.idOf(1);

  void signIn(AdminStaffRole role) =>
      when(() => session.currentStaff).thenReturn(
        AdminCurrentStaff(
          userId: 's',
          email: 'e',
          displayName: 'S',
          role: role,
        ),
      );

  setUp(() {
    session = _MockSession();
    source = FakeUserProfileRemoteDataSource.withClock(
      session,
      () => DateTime.utc(2026, 11, 30),
    );
  });

  Future<AdminUserProfileResponse> get(String? caseId) => source.getUser(
    userId: id1,
    accessReason: AdminUserAccessReason.userSupport,
    caseId: caseId,
  );

  test('admin and super admin get the full view with the full phone', () async {
    for (final role in [AdminStaffRole.admin, AdminStaffRole.superAdmin]) {
      signIn(role);
      final view = await get(null) as AdminUserProfileFullView;
      expect(view.phone, '+77010000001');
      expect(view.consents, hasLength(3));
    }
  });

  test('a moderator with a case gets the case-linked view', () async {
    signIn(AdminStaffRole.moderator);
    final view = await get('case-1') as AdminUserProfileCaseLinkedView;
    expect(view.phoneLast4, '0001');
    expect(view.consents, hasLength(3));
    expect(view.linkedCaseId, 'case-1');
  });

  test('a moderator without a case and support get the basic view', () async {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      signIn(role);
      final view = await get(null);
      expect(view, isA<AdminUserProfileBasicView>());
      expect((view as AdminUserProfileBasicView).phoneLast4, '0001');
    }
  });

  test('an unknown user and an unlinked case are refused', () async {
    signIn(AdminStaffRole.moderator);
    await expectLater(
      source.getUser(
        userId: 'nobody',
        accessReason: AdminUserAccessReason.userSupport,
      ),
      throwsA(predicate((e) => _code(e) == 'USER_NOT_FOUND')),
    );
    await expectLater(
      get(FakeUserProfileRemoteDataSource.unlinkedCaseId),
      throwsA(predicate((e) => _code(e) == 'ADMIN_CASE_LINK_INVALID')),
    );
  });

  test('the lists page, and an empty user has none', () async {
    final source = FakeUserTabRemoteDataSource.withClock(
      () => DateTime.utc(2026, 11, 30),
    );
    final first = await source.loadTab(
      userId: id1,
      tab: UserProfileTab.eventsJoined,
      page: 1,
      limit: 20,
    );
    expect(first.rows, hasLength(20));
    expect(first.totalPages, 2);
    final second = await source.loadTab(
      userId: id1,
      tab: UserProfileTab.eventsJoined,
      page: 2,
      limit: 20,
    );
    expect(second.rows, hasLength(5));
    final empty = await source.loadTab(
      userId: FakeUserSeed.idOf(2),
      tab: UserProfileTab.blocksBy,
      page: 1,
      limit: 20,
    );
    expect(empty.rows, isEmpty);
  });
}
