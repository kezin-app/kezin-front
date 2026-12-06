import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  group('case route contracts', () {
    test('equal ids are equal contracts and different ones are not', () {
      expect(
        const AdminCaseRouteContract(caseId: 'a'),
        const AdminCaseRouteContract(caseId: 'a'),
      );
      expect(
        const AdminCaseGroupRouteContract(caseGroupId: 'a'),
        isNot(const AdminCaseGroupRouteContract(caseGroupId: 'b')),
      );
      expect(
        const AdminInvitationFileRouteContract(groupId: 'a'),
        const AdminInvitationFileRouteContract(groupId: 'a'),
      );
    });

    test('the registry tells the three kinds apart', () {
      final opened = <String>[];
      final registry = AdminRouteRegistry()
        ..register<AdminCaseRouteContract>((c) => opened.add(c.caseId));

      expect(
        registry.canOpen(const AdminCaseRouteContract(caseId: 'a')),
        isTrue,
      );
      expect(
        registry.canOpen(const AdminCaseGroupRouteContract(caseGroupId: 'a')),
        isFalse,
      );
      expect(
        registry.canOpen(const AdminInvitationFileRouteContract(groupId: 'a')),
        isFalse,
      );
      registry.open(const AdminCaseRouteContract(caseId: 'a'));
      expect(opened, ['a']);
    });
  });
}
