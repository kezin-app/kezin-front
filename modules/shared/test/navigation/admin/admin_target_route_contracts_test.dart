import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  group('target route contracts', () {
    test('a profile contract carries the case it is opened from', () {
      expect(
        const AdminUserProfileRouteContract(userId: 'u', caseId: 'c'),
        const AdminUserProfileRouteContract(userId: 'u', caseId: 'c'),
      );
      expect(
        const AdminUserProfileRouteContract(userId: 'u', caseId: 'c'),
        isNot(const AdminUserProfileRouteContract(userId: 'u')),
      );
    });

    test('an event contract carries the case it is opened from', () {
      expect(
        const AdminEventRouteContract(eventId: 'e', caseId: 'c'),
        isNot(const AdminEventRouteContract(eventId: 'e')),
      );
    });

    test('a user action contract is told apart by the user', () {
      expect(
        const AdminUserActionRouteContract(userId: 'u'),
        const AdminUserActionRouteContract(userId: 'u'),
      );
      expect(
        const AdminUserActionRouteContract(userId: 'u'),
        isNot(const AdminUserActionRouteContract(userId: 'v')),
      );
    });

    test('the registry hides a link until an opener is registered', () {
      final registry = AdminRouteRegistry();
      const profile = AdminUserProfileRouteContract(userId: 'u');
      expect(registry.canOpen(profile), isFalse);
      registry.register<AdminUserProfileRouteContract>((_) {});
      expect(registry.canOpen(profile), isTrue);
      expect(
        registry.canOpen(const AdminEventRouteContract(eventId: 'e')),
        isFalse,
      );
    });
  });
}
