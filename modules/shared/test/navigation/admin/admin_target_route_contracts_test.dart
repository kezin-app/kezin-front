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
