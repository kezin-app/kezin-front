import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('a group and a file open below the moderation section', () {
    expect(
      AdminModerationNavigationPaths.groupOf('group-1'),
      '/home/moderation/groups/group-1',
    );
    expect(
      AdminModerationNavigationPaths.fileOf('file-1'),
      '/home/moderation/files/file-1',
    );
  });

  test('the section screens have fixed paths', () {
    expect(
      AdminModerationNavigationPaths.ageReviews,
      '/home/moderation/age-reviews',
    );
    expect(AdminModerationNavigationPaths.alerts, '/home/moderation/alerts');
    expect(
      AdminModerationNavigationPaths.stopWords,
      '/home/moderation/stop-words',
    );
  });

  test('an id with a slash cannot leave its path segment', () {
    expect(
      AdminModerationNavigationPaths.groupOf('a/b'),
      '/home/moderation/groups/a%2Fb',
    );
  });

  test('the paths sit under the moderation section', () {
    for (final path in [
      AdminModerationPaths.casePage,
      AdminModerationPaths.userActionPage,
      AdminModerationNavigationPaths.groupPage,
      AdminModerationNavigationPaths.filePage,
      AdminModerationNavigationPaths.ageReviews,
      AdminModerationNavigationPaths.alerts,
      AdminModerationNavigationPaths.stopWords,
    ]) {
      expect(path, startsWith('/home/${AdminSection.moderation.segment}/'));
    }
  });
}
