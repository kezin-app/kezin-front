import 'package:admin_moderation/admin_moderation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test(
    'registers an opener for a case, a group, a file and the age reviews',
    () {
      final registry = AdminRouteRegistry();
      final opened = <String>[];

      registerAdminModerationRoutes(registry, opened.add);

      expect(
        registry.canOpen(const AdminCaseRouteContract(caseId: 'c')),
        isTrue,
      );
      expect(
        registry.canOpen(const AdminCaseGroupRouteContract(caseGroupId: 'g')),
        isTrue,
      );
      expect(
        registry.canOpen(const AdminInvitationFileRouteContract(groupId: 'f')),
        isTrue,
      );
      registry
        ..open(const AdminCaseRouteContract(caseId: 'case-1'))
        ..open(const AdminCaseGroupRouteContract(caseGroupId: 'group-1'))
        ..open(const AdminInvitationFileRouteContract(groupId: 'file-1'))
        ..open(const AdminAgeReviewsRouteContract())
        ..open(const AdminStopWordsRouteContract());
      expect(registry.canOpen(const AdminAgeReviewsRouteContract()), isTrue);
      expect(registry.canOpen(const AdminStopWordsRouteContract()), isTrue);
      expect(opened, [
        '/home/moderation/cases/case-1',
        '/home/moderation/groups/group-1',
        '/home/moderation/files/file-1',
        '/home/moderation/age-reviews',
        '/home/moderation/stop-words',
      ]);
    },
  );

  test('an id with a slash cannot leave its path segment', () {
    expect(
      AdminModerationPaths.caseOf('a/b'),
      '/home/moderation/cases/a%2Fb',
    );
  });

  test('the paths sit under the moderation section', () {
    for (final path in [
      AdminModerationPaths.queue,
      AdminModerationPaths.cases,
      AdminModerationPaths.groups,
      AdminModerationPaths.files,
      AdminModerationPaths.ageReviews,
      AdminModerationPaths.stopWords,
    ]) {
      expect(path, startsWith(AdminSection.moderation.segment));
    }
  });
}
