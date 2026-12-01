import 'package:admin_events/admin_events.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  group('AdminEventsPaths', () {
    test('an event card is a path under the events section', () {
      expect(AdminEventsPaths.eventOf('e-1'), '/home/events/e-1');
    });

    test('the case the card is opened from is a query parameter', () {
      expect(
        AdminEventsPaths.eventOf('e-1', caseId: 'case 1'),
        '/home/events/e-1?caseId=case+1',
      );
    });

    test('the section path is the segment of AdminSection.events', () {
      expect(AdminEventsPaths.list, AdminSection.events.segment);
    });
  });

  test('the event route contract opens the card with its case', () {
    final registry = AdminRouteRegistry();
    final paths = <String>[];
    registerAdminEventsRoutes(registry, paths.add);

    const contract = AdminEventRouteContract(eventId: 'e-2', caseId: 'c-9');
    expect(registry.canOpen(contract), isTrue);
    registry
      ..open(contract)
      ..open(const AdminEventRouteContract(eventId: 'e-3'));

    expect(paths, ['/home/events/e-2?caseId=c-9', '/home/events/e-3']);
  });
}
