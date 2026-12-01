import 'package:client_app/src/common/presentation/navigation/build_client_route_registry.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('EventRouteContract opener (Story 103.2, D5)', () {
    ClientRouteRegistry build(void Function(String eventId)? openEvent) =>
        buildClientRouteRegistry(
          SignInRequest(),
          RegistrationRequest(),
          openPhoneVerification: () async => true,
          openEvent: openEvent,
        );

    test('opens the event page by id, without any sign-in check', () {
      final opened = <String>[];
      final registry = build(opened.add);

      expect(registry.canOpen(const EventRouteContract('e-1')), isTrue);
      registry.open(const EventRouteContract('e-1'));

      expect(opened, ['e-1']);
    });

    test('has no opener without openEvent', () {
      expect(build(null).canOpen(const EventRouteContract('e-1')), isFalse);
    });

    test('contracts of the same event are equal', () {
      expect(
        const EventRouteContract('e-1'),
        const EventRouteContract('e-1'),
      );
      expect(
        const EventRouteContract('e-1'),
        isNot(const EventRouteContract('e-2')),
      );
    });
  });
}
