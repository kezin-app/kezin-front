import 'package:client_app/src/common/presentation/navigation/build_link_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('an event link opens the event page, in any language (103.2)', () {
    final router = buildLinkRouter();

    expect(
      router.resolve(Uri.parse('https://kezin.kz/e/abc-1')),
      const EventRouteContract('abc-1'),
    );
    expect(
      router.resolve(Uri.parse('https://kezin.kz/ru/e/abc-1')),
      const EventRouteContract('abc-1'),
    );
  });
}
