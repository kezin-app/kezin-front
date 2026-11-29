import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  group('staff alert route contracts', () {
    test('an incident contract carries the incident', () {
      expect(
        const AdminIncidentRouteContract(incidentId: 'i'),
        const AdminIncidentRouteContract(incidentId: 'i'),
      );
      expect(
        const AdminIncidentRouteContract(incidentId: 'i'),
        isNot(const AdminIncidentRouteContract(incidentId: 'j')),
      );
    });

    test('the registry hides a link until an opener is registered', () {
      final registry = AdminRouteRegistry();
      const alerts = AdminStaffAlertsRouteContract();
      const count = AdminKzUserCountRouteContract();
      expect(registry.canOpen(alerts), isFalse);
      expect(registry.canOpen(count), isFalse);
      registry.register<AdminStaffAlertsRouteContract>((_) {});
      expect(registry.canOpen(alerts), isTrue);
      expect(registry.canOpen(count), isFalse);
    });
  });
}
