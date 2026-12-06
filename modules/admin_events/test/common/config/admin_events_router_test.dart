import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

void main() {
  test('the events router reads its event path from the shared paths', () {
    expect(AdminEventsPaths.eventSegment, ':eventId');
    expect(
      AdminEventsPaths.eventPage,
      '/home/${AdminSection.events.segment}/${AdminEventsPaths.eventSegment}',
    );
  });
}
