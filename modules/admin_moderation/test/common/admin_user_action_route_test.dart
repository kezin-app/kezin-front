import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('the user action path opens the step that registers the case', () {
    expect(
      AdminModerationPaths.userActionOf('u 1'),
      '/home/moderation/user-action/u%201',
    );
  });

  test('a case path can ask for the action dialog', () {
    expect(
      AdminModerationPaths.caseOf('c1', applyAction: true),
      '/home/moderation/cases/c1?applyAction=true',
    );
    expect(AdminModerationPaths.caseOf('c1'), '/home/moderation/cases/c1');
  });
}
