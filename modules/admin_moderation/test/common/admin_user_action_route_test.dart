import 'package:admin_moderation/admin_moderation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('the user action contract opens the step that registers the case', () {
    final registry = AdminRouteRegistry();
    final opened = <String>[];
    registerAdminModerationRoutes(registry, opened.add);
    const contract = AdminUserActionRouteContract(userId: 'u 1');
    expect(registry.canOpen(contract), isTrue);
    registry.open(contract);
    expect(opened, ['/home/moderation/user-action/u%201']);
  });

  test('a case path can ask for the action dialog', () {
    expect(
      AdminModerationPaths.caseOf('c1', applyAction: true),
      '/home/moderation/cases/c1?applyAction=true',
    );
    expect(AdminModerationPaths.caseOf('c1'), '/home/moderation/cases/c1');
  });
}
